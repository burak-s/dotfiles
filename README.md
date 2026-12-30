# dotfiles

Kişisel NixOS, Neovim, tmux, zsh, Ghostty, Git ve Pi ayarlarım.

## Ortam

- **NixOS** — flake tabanlı sistem yapılandırması, KDE Plasma, Tailscale, AdGuard Home ve Vaultwarden.
- **Neovim 0.12+** — yerleşik `vim.pack`, LSP ve completion; Zed One Dark (onedarkpro), fzf-lua, Treesitter, Gitsigns, Diffview ve `snacks.image`. Go, Rust, JS/TS, Lua ve altyapı dosyaları için dil sunucuları.
- **tmux** — `Ctrl-a` prefix, Vim tarzı pane gezinmesi, Türkçe klavyeye uygun bölme tuşları ve pi popup.
- **zsh** — Oh My Zsh / Eastwood, autosuggestions, syntax highlighting, fzf ve zoxide.
- **Ghostty** — açık/koyu One Dark (Zed One Dark / Atom One Light), JetBrains Mono ve clipboard kısayolları.
- **Debian sunucu** — `debian/packages.txt` beyan edilen manuel paket listesi; `debian/apply.sh` farkı raporlar, eksikleri kurar, fazlaları temizler.
- **Pi** — model ve arayüz tercihleri, ortak agent kuralları ve yerel model yolu içermeyen ses ayarı şablonu. Kimlik bilgileri ve oturumlar dahil değildir.

## Araçlar

Go, Rust, Node.js 26, kubectl, AWS CLI v2, MongoDB Database Tools; git, ripgrep, fzf ve sistem teşhis araçları.

## Dizinler

```text
config/
├── ghostty/       # Terminal
├── git/           # Kullanıcı kimliği ve global ignore
├── nvim/          # Editör, Lua modülleri ve plugin lockfile
├── pi/            # Agent ayarları
├── tmux/          # Multiplexer
└── zsh/           # Ortak shell ayarları
nixos/
├── configuration.nix
├── hardware-configuration.nix
├── server-tools.nix
├── editors.nix
├── shell.zsh
├── adguardhome.nix
├── vaultwarden.nix
└── experiments/
debian/
├── apply.sh       # Paket listesini uygula/denetle (--check, --prune)
└── packages.txt   # Sunucudaki apt-mark showmanual listesi
flake.nix
flake.lock
```

NixOS yapılandırması kendi donanımıma ve kullanıcı hesabıma özeldir.
