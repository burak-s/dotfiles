# Oh My Zsh ve eklentiler NixOS tarafindan yuklenir.
CASE_SENSITIVE="false"
HYPHEN_INSENSITIVE="true"
COMPLETION_WAITING_DOTS="true"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_USE_ASYNC=true
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
bindkey '^[[C' autosuggest-accept
bindkey '^[[F' autosuggest-accept

# eastwood temasina kullanici@makine ekle (SSH'de hangi cihazda/hesapta oldugunu goster).
# shell.zsh omz'den once yuklendigi icin hook, tema PROMPT'u kurduktan sonra calisir.
# Renk eastwood'un kose dizisiyle ayni cyan; guard her redraw'de tekrar eklenmesin.
autoload -Uz add-zsh-hook
eastwood_host() {
  # Tek tırnak: $fg[cyan] expand edilmesin, literal kalsın.
  # Guard da aynı literal'e baksın ki her redraw'de tekrar eklenmesin.
  [[ $PROMPT != *'fg[cyan]%}%n@%m'* ]] && \
    PROMPT='%{$fg[cyan]%}%n@%m%{$reset_color%} '"$PROMPT"
}
add-zsh-hook precmd eastwood_host

# Makineye ozel SDK yollari ve otomatik ssh-agent baslatma alinmadi.
typeset -U path PATH
path=("$HOME/.local/bin" $path)
[[ -d "$HOME/go/bin" ]] && path=("$HOME/go/bin" $path)
# .zshenv icindeki kosulsuz Cargo source yerine guvenli kontrol.
[[ -r "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

goinstall() {
    local v="${1:?Usage: goinstall VERSION}"
    local arch="amd64"

    case "$(uname -m)" in
        x86_64) arch="amd64" ;;
        aarch64|arm64) arch="arm64" ;;
        *) echo "Unsupported architecture"; return 1 ;;
    esac

    curl -fsSL "https://go.dev/dl/go${v}.linux-${arch}.tar.gz" -o /tmp/go.tar.gz &&
    sudo rm -rf /usr/local/go &&
    sudo tar -xzf /tmp/go.tar.gz -C /usr/local &&
    rm /tmp/go.tar.gz &&
    /usr/local/go/bin/go version
}
