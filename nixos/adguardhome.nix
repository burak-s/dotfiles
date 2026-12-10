{ ... }:

{
  services.adguardhome = {
    enable = true;
    # Bind to all interfaces (0.0.0.0) instead of the LAN IP: the IP
    # only arrives once DHCP completes, and binding to a specific address
    # makes AdGuardHome crash at boot ("bind: cannot assign requested
    # address") and on every network flap. 0.0.0.0 always exists.
    # Clients still reach it at http://192.168.1.30:3000 and :53.
    # host/port secenekleri kaldirildi (deprecated); web UI adresi artik
    # settings.http.address. 0.0.0.0: DHCP tamamlanmadan IP atanmadigindan
    # specific address ile 'bind: cannot assign requested address' crash'i
    # oluyordu; 0.0.0.0 her zaman var.
    settings.http.address = "0.0.0.0:3000";

    # Nix is the source of truth: this yaml is regenerated from the
    # settings below on every service start. Change things HERE + rebuild,
    # NOT in the web UI (web UI changes get wiped on restart).
    mutableSettings = false;

    openFirewall = true;

    settings = {
      dns = {
        bind_hosts = [ "0.0.0.0" ];
        port = 53;

        upstream_dns = [
          "https://cloudflare-dns.com/dns-query"
        ];

        bootstrap_dns = [
          "1.1.1.1"
          "1.0.0.1"
        ];

        cache_size = 4194304;
      };

      filtering = {
        protection_enabled = true;
        filtering_enabled = true;
      };

      filters = [
        {
          enabled = true;
          url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
          name = "AdGuard DNS filter";
          id = 1;
        }
      ];
    };
  };
}
