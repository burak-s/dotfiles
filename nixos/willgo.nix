# willgo server + tum bagimliliklari (PostgreSQL+PostGIS, Redis, NATS
# JetStream, ClickHouse, Meilisearch) NixOS servisi olarak.
#
# JWT RSA anahtarlari systemd LoadCredential ile verilir (PEM cok satirli
# oldugu icin environmentFile'a konamaz):
#   /etc/willgo/jwt.key  (600, root)
#   /etc/willgo/jwt.pub  (644, root)
# Diger sifirlar (DB_PASSWORD, AES_SECRET, HMAC_SECRET, ...) /etc/willgo.env
# icinde; dosya systemd EnvironmentFile olarak okunur ve modulun urettigi
# varsayilanlari ezer.
{ ... }: {
  services.willgo = {
    enable = true;
    appEnv = "production";
    jwtPrivateKeyFile = "/etc/willgo/jwt.key";
    jwtPublicKeyFile = "/etc/willgo/jwt.pub";
    environmentFile = "/etc/willgo.env";

    # Bagimlilik servisleri (PostgreSQL, Redis, NATS, ClickHouse, Meili)
    # sadece loopback'te dinlesin; sifresiz olduklarindan aga acilmamali.
    bindAddress = "127.0.0.1";

    # willgo.env DB_USER=burak kullaniyor; rol + trust satiri onunla eslesmeli
    # (yoksa 127.0.0.1'de bile sifre sorar ve rol sifresiz oldugundan asagida
    # SASL hatasi verir).
    postgres.user = "burak";

    # openFirewall KULLANILMADI: o secenek 5432/6379/4222/9000/7700 portlarini
    # da acar (sifresiz servisler). Yalnizca API portu asagida acilir.
  };

  # Yerel agdan sadece willgo API'si erisilebilir (192.168.1.30:8080).
  # App zaten 0.0.0.0'da dinliyor; sunucu disindan curl test edilirken
  # makinenin kendisinden deneme yanıltıcı olur (lo uzerinden gecer).
  networking.firewall.allowedTCPPorts = [ 8080 ];
}
