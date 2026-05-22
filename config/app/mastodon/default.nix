{ lib, ... }:
{
  service.useHostStore = true;
  service.volumes = [
    "./data/mastodon/mastodon:/var/lib/mastodon"
    "./data/mastodon/redis:/var/lib/redis"
    "./data/mastodon/postgresql:/var/lib/postgresql"
  ];

  nixos.configuration = {
    services.mastodon = {
      enable = true;
      user = "mastodon";
      group = "mastodon";

      enableUnixSocket = true;
      configureNginx = true;

      localDomain = "don.fedi.thotep.net";
      trustedProxy = "127.0.0.1/32,10.64.0.0/24";
      streamingProcesses = 1;

      database.user = "mastodon";
      smtp.fromAddress = "no-reply@don.fedi.thotep.net";

      extraConfig = {
        ALLOWED_PRIVATE_ADDRESSES = "100.64.0.0/10";
        SINGLE_USER_MODE = "true";
      };
    };

    services.nginx.recommendedProxySettings = lib.mkForce false;
    services.nginx.virtualHosts."don.fedi.thotep.net" = {
      forceSSL = false;
      enableACME = false;

      listen = [
        {
          addr = "0.0.0.0";
          port = 8080;
          ssl = false;
        }
      ];

      locations."/".extraConfig = ''
        set_real_ip_from 10.64.0.0/24;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto https;
      '';

      locations."@proxy".extraConfig = ''
        set_real_ip_from 10.64.0.0/24;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto https;
      '';

      locations."/api/v1/streaming".extraConfig = ''
        set_real_ip_from 10.64.0.0/24;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto https;
      '';
    };
  };
}
