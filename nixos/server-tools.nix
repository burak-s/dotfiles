{ pkgs, ... }:

{
  imports = [ ./editors.nix ];

  # Mevcut sunucu kullanıcının adı farklıysa burak kısmını değiştir.
  users.users.burak.shell = pkgs.zsh;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    ohMyZsh = {
      enable = true;
      theme = "eastwood";
      # oh-my-zsh docker plugin'i podman'in surumunu (6.x) eski Docker sanip
      # store'daki 0444 _docker tamamlamasini cache'e kopyalamaya calisiyor ve
      # "Erisim engellendi" veriyor. Podman/docker tamamlamalari zaten NixOS
      # tarafindan site-functions'a kuruluyor.
      plugins = [ "git" "kubectl" "docker-compose" "fzf" "man" ];
    };
    interactiveShellInit = ''
      source ${../config/zsh/common.zsh}
    '' + builtins.readFile ./shell.zsh;
  };

  programs.zoxide.enable = true;

  fonts.packages = with pkgs; [ jetbrains-mono ];
  environment.variables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";

  environment.systemPackages = with pkgs; [
    git
    keychain   # ssh-agent'te anahtar sifresini bir kez sorar
    fzf
    ripgrep
    btop       # CPU / RAM / süreç takibi
    ncdu       # Diskte ne yer kaplıyor?
    lsof       # Dosya / port hangi süreçte?
    dnsutils   # dig / DNS teşhisi
    curl       # HTTP / health check
    jq         # JSON çıktıları
    openssl    # Sertifika / TLS teşhisi
    kubectl
    kubectx    # kubectx / kubens bağlam ve namespace geçişi
    kubernetes-helm # helm (Kubernetes paket yöneticisi)
    awscli2    # AWS CLI v2
    mongodb-tools # mongodump, mongorestore, mongoimport, mongoexport
    nodejs_26  # Node 26
    go
    rustc
    cargo
    rustfmt
    clippy
    trivy
    # Ghostty uygulaması değil, SSH için yalnız terminal tanımı.
    ghostty.terminfo
  ];

  users.users.burak.packages = with pkgs; [
    ghostty
  ];
}
