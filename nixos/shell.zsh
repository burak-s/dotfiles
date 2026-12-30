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

# SSH anahtari: sifreyi oturum basina bir kez sor, agent'a ekle (keychain).
# Agent'ta anahtar zaten varsa hic sormaz; systemd ssh-agent soketini kullanir.
if command -v keychain >/dev/null 2>&1 && [[ -r "$HOME/.ssh/id_ed25519" ]]; then
  eval "$(keychain --eval --quiet id_ed25519)"
fi

# Open Proxy
alias proxied='sudo tailscale set --exit-node=100.125.42.25'
alias not-proxied='sudo tailscale set --exit-node='
