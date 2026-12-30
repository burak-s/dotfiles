#!/usr/bin/env bash
# Debian sunucu yönetimi: paket listesini uygula / denetle.
#
# Kaynak gerçek: debian/packages.txt. Bu dosya sunucudaki `apt-mark showmanual`
# çıktısından türetildi; sunucu ile arasındaki farkı bu script raporlar.
#
# Kullanım (sunucuda repo klonluysa):
#   ./debian/apply.sh --check     # sadece rapor; değişiklik yapmaz (root gerekmez)
#   sudo ./debian/apply.sh        # eksikleri kur, otomatik işaretlileri manuel yap
#   sudo ./debian/apply.sh --prune  # + listede olmayan fazlaları kaldır (onay ister)
#   sudo ./debian/apply.sh --yes    # onay sorma
#
# Davranış:
#   - Docker/Tailscale paketleri eksikse resmî depoları kendisi ekler.
#   - --prune; required/important öncelikli paketleri, çekirdek/boot/ssh
#     paketlerini asla kaldırmaz.
#   - ufw'yi etkinleştirmez (kural seti olmadan açmak SSH'i kesebilir).
set -euo pipefail

SCRIPT_PATH=$(readlink -f -- "${BASH_SOURCE[0]}")
REPO_DIR=$(cd -- "$(dirname -- "$SCRIPT_PATH")/.." && pwd)
PKG_FILE=${PKG_FILE:-"$REPO_DIR/debian/packages.txt"}

CHECK_ONLY=0
PRUNE=0
ASSUME_YES=0
ORIG_ARGS=("$@")
APT_OPTS=(-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

log()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$SCRIPT_PATH"
}

while (($#)); do
  case $1 in
    --check)   CHECK_ONLY=1 ;;
    --prune)   PRUNE=1 ;;
    --yes|-y)  ASSUME_YES=1 ;;
    --help|-h) usage; exit 0 ;;
    *) die "Bilinmeyen seçenek: $1 (--help)" ;;
  esac
  shift
done

[[ -r $PKG_FILE ]] || die "Paket listesi okunamadı: $PKG_FILE"
command -v apt-get >/dev/null || die "apt-get bulunamadı; bu script Debian içindir."

# --- Durum tespiti ----------------------------------------------------------

declare -a DECLARED=()
declare -A DECLARED_SET=() MANUAL=()
declare -a MISSING=() AUTO_ONLY=() EXTRA=()

load_declared() {
  mapfile -t DECLARED < <(sed -e 's/#.*//' "$PKG_FILE" | tr -d '[:blank:]' | sed '/^$/d' | sort -u)
  ((${#DECLARED[@]})) || die "$PKG_FILE boş."
  local p
  for p in "${DECLARED[@]}"; do
    DECLARED_SET[$p]=1
    [[ $p =~ ^[a-z0-9][a-z0-9+.-]*$ ]] || die "Geçersiz paket adı: $p"
  done
}

load_manual() {
  local p
  while read -r p; do MANUAL[$p]=1; done < <(apt-mark showmanual)
}

is_installed() {
  dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'install ok installed'
}

collect_state() {
  local p
  MISSING=(); AUTO_ONLY=(); EXTRA=()
  for p in "${DECLARED[@]}"; do
    if ! is_installed "$p"; then
      MISSING+=("$p")
    elif [[ -z ${MANUAL[$p]:-} ]]; then
      AUTO_ONLY+=("$p")
    fi
  done
  for p in "${!MANUAL[@]}"; do
    [[ -n ${DECLARED_SET[$p]:-} ]] || EXTRA+=("$p")
  done
  if ((${#EXTRA[@]})); then mapfile -t EXTRA < <(printf '%s\n' "${EXTRA[@]}" | sort); fi
}

# --- Resmî depolar ----------------------------------------------------------

ensure_docker_repo() {
  [[ -f /etc/apt/sources.list.d/docker.list ]] && return 0
  log "Docker deposu ekleniyor"
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  # shellcheck disable=SC1091
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian ${VERSION_CODENAME} stable" \
    > /etc/apt/sources.list.d/docker.list
}

ensure_tailscale_repo() {
  [[ -f /etc/apt/sources.list.d/tailscale.list ]] && return 0
  log "Tailscale deposu ekleniyor"
  # shellcheck disable=SC1091
  . /etc/os-release
  curl -fsSL "https://pkgs.tailscale.com/stable/debian/${VERSION_CODENAME}.noarmor.gpg" \
    -o /usr/share/keyrings/tailscale-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/debian ${VERSION_CODENAME} main" \
    > /etc/apt/sources.list.d/tailscale.list
}

need_repo_for() {
  local p
  for p in "${MISSING[@]}"; do
    case $p in
      docker-*|containerd.io) return 0 ;;
    esac
  done
  return 1
}

need_repo_for_tailscale() {
  local p
  for p in "${MISSING[@]}"; do
    case $p in
      tailscale*) return 0 ;;
    esac
  done
  return 1
}

# --- Uygulama ---------------------------------------------------------------

run_apt() { DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt-get "${APT_OPTS[@]}" "$@"; }

install_missing() {
  local -a failed=()
  local p
  log "Eksik paketler kuruluyor (${#MISSING[@]})"
  if run_apt install "${MISSING[@]}"; then return 0; fi
  warn "Toplu kurulum başarısız; paketler tek tek denenecek"
  for p in "${MISSING[@]}"; do
    run_apt install "$p" || failed+=("$p")
  done
  ((${#failed[@]} == 0)) || { warn "Kurulamayan: ${failed[*]}"; return 1; }
}

mark_manual() {
  ((${#AUTO_ONLY[@]})) || return 0
  log "Manuel işaretleniyor (${#AUTO_ONLY[@]})"
  apt-mark manual "${AUTO_ONLY[@]}" >/dev/null
}

is_protected() {
  local p=$1 prio
  case $p in
    linux-image-*|linux-headers-*|grub-*|initramfs-tools|init|systemd|systemd-sysv|sysvinit-utils)
      return 0 ;;
    openssh-server|cloud-init|cloud-guest-utils|qemu-guest-agent|sudo|dpkg|apt|libc6|libc-bin)
      return 0 ;;
  esac
  prio=$(dpkg-query -W -f='${Priority}' "$p" 2>/dev/null || true)
  [[ $prio == required || $prio == important ]]
}

prune_extras() {
  local -a removable=() kept=()
  local p answer
  for p in "${EXTRA[@]}"; do
    if is_protected "$p"; then kept+=("$p"); else removable+=("$p"); fi
  done

  if ((${#kept[@]})); then
    warn "Korunan fazlalar (kaldırılmayacak): ${kept[*]}"
  fi
  ((${#removable[@]})) || { log "Kaldırılacak fazla paket yok"; return 0; }

  log "Kaldırılacak fazlalar (${#removable[@]})"
  info "${removable[*]}"
  if ((!ASSUME_YES)); then
    read -r -p "Purge edilsin mi? [y/N] " answer
    [[ $answer == [yY] ]] || { log "Atlandı"; return 0; }
  fi
  run_apt purge "${removable[@]}"
}

enable_units() {
  local u
  for u in docker ssh tailscaled; do
    systemctl list-unit-files --type=service --no-legend "$u.service" 2>/dev/null | grep -q . || continue
    if systemctl enable --now "$u" >/dev/null 2>&1; then
      info "$u etkin ve çalışıyor"
    else
      warn "$u etkinleştirilemedi"
    fi
  done
}

report_check() {
  local drift=0
  log "Beyan edilen: ${#DECLARED[@]} paket | manuel kurulu: ${#MANUAL[@]}"

  if ((${#MISSING[@]})); then
    drift=1
    warn "Kurulu değil (${#MISSING[@]}): ${MISSING[*]}"
  fi
  if ((${#AUTO_ONLY[@]})); then
    drift=1
    warn "Kurulu ama manuel işaretli değil (${#AUTO_ONLY[@]}): ${AUTO_ONLY[*]}"
  fi
  if ((${#EXTRA[@]})); then
    drift=1
    warn "Listede yok (${#EXTRA[@]}): ${EXTRA[*]}"
  fi

  if ((drift)); then
    info "Uygulamak için: sudo $0 $([[ $PRUNE == 1 ]] && echo --prune)"
    return 1
  fi
  log "Sunucu listedeki durumda."
}

# --- Akış -------------------------------------------------------------------

load_declared
load_manual
collect_state

if ((CHECK_ONLY)); then
  report_check
  exit $?
fi

((EUID == 0)) || exec sudo -- "$SCRIPT_PATH" "${ORIG_ARGS[@]}"

if need_repo_for; then ensure_docker_repo; fi
if need_repo_for_tailscale; then ensure_tailscale_repo; fi

if ((${#MISSING[@]})); then
  log "apt-get update"
  DEBIAN_FRONTEND=noninteractive apt-get update
  install_missing
  # Yeni kurulanların bağımlılık durumunu yeniden oku.
  load_manual
  collect_state
fi

mark_manual

if ((${#EXTRA[@]})); then
  if ((PRUNE)); then
    prune_extras
  else
    warn "Listede olmayan manuel paketler (${#EXTRA[@]}): ${EXTRA[*]}"
    info "Kaldırmak için: sudo $0 --prune"
  fi
fi

if ! command -v systemctl >/dev/null || [[ ! -d /run/systemd/system ]]; then
  warn "systemd çalışmıyor (konteyner?); servisler etkinleştirilmedi"
else
  enable_units
fi

log "Bitti. Doğrulama: $0 --check"
