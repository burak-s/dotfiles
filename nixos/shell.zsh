# Ortak shell ayarlari config/zsh/common.zsh icinde.
# Bu dosya mevcut NixOS makinesine ozel kisayollari tutar.

# --- Konsol / KDE Plasma yönetimi -------------------------------------------
# Plasma (Wayland) oturumunu bulundugun tty'de baslat (display manager yok).
# Oturumu kapatinca ayni tty'de shell promptuna donersin.
alias plasma='exec startplasma-wayland'

# Artik gereksiz: display manager yok. Plasma'da "Oturumu Kapat" yeterli.
alias nogui='echo "Display manager yok; Plasma oturumundan cikman yeterli."'

# NixOS shortened aliases (dotfiles / flake tabanli)
alias ncd='cd ~/repos/dotfiles/nixos'
alias nrbuild='sudo nixos-rebuild build --flake ~/repos/dotfiles#nixos'
alias nrdry='sudo nixos-rebuild dry-build --flake ~/repos/dotfiles#nixos'
alias nrtest='sudo nixos-rebuild test --flake ~/repos/dotfiles#nixos'
alias nrswitch='sudo nixos-rebuild switch --flake ~/repos/dotfiles#nixos'
alias nix-garbage='sudo nix-collect-garbage -d'

# Open Proxy
alias proxied='sudo tailscale set --exit-node=100.125.42.25'
alias not-proxied='sudo tailscale set --exit-node='

# --- willgo server yigin yonetimi -------------------------------------------
# Tum bagimliliklar (PostgreSQL+PostGIS, Redis, NATS, ClickHouse, Meilisearch)
# ve init (oneshot) unitleri tek komutla. Sira systemd 'after/requires'
# iliskileriyle zaten garanti; init scriptleri idempotent, tekrar start zararsiz.
declare -a WILLGO_UNITS=(
  willgo-postgres-init.service
  willgo-nats-init.service
  willgo-clickhouse-init.service
  postgresql.service
  redis-willgo.service
  nats.service
  clickhouse.service
  meilisearch.service
  willgo.service
)

# Tum yigini baslat (already-running'ler no-op).
willgo-up() { sudo systemctl start $WILLGO_UNITS }

# Tum yigini durdur (app + bagimliliklar; oneshot init'ler kapanmaz, RemainAfterExit).
willgo-down() {
  sudo systemctl stop willgo.service postgresql.service redis-willgo.service \
    nats.service clickhouse.service meilisearch.service
}

# Tam yeniden baslatma: down + up.
willgo-restart() { willgo-down && willgo-up }

# Yigin durumu: tum unit'lerin tek satirlik ozeti.
willgo-status() { systemctl status --no-pager $WILLGO_UNITS }

# App loglarini takip et.
willgo-logs() { sudo journalctl -fu willgo.service }

# Hizli saglik kontrolu: API ve bagimlilik portlari (loopback).
willgo-ping() {
  curl -s -o /dev/null -w 'willgo API :8080 -> %{http_code}\n' http://127.0.0.1:8080/
  (echo > /dev/tcp/127.0.0.1/5432) 2>/dev/null && echo 'postgres  :5432 -> acik' || echo 'postgres  :5432 -> KAPALI'
  (echo > /dev/tcp/127.0.0.1/6379) 2>/dev/null && echo 'redis     :6379 -> acik' || echo 'redis     :6379 -> KAPALI'
  (echo > /dev/tcp/127.0.0.1/4222) 2>/dev/null && echo 'nats      :4222 -> acik' || echo 'nats      :4222 -> KAPALI'
  (echo > /dev/tcp/127.0.0.1/9000) 2>/dev/null && echo 'clickhouse:9000 -> acik' || echo 'clickhouse:9000 -> KAPALI'
  (echo > /dev/tcp/127.0.0.1/7700) 2>/dev/null && echo 'meili     :7700 -> acik' || echo 'meili     :7700 -> KAPALI'
}
