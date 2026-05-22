_: {
  service.useHostStore = true;

  service.ports = [
    "21515:8080"
  ];

  nixos.configuration = {
    services.nginx.enable = true;
    services.nginx.virtualHosts."_" = {
      listen = [
        {
          addr = "0.0.0.0";
          port = 8080;
          ssl = false;
        }
      ];

      locations."/" = {
        return = ''200 "ok"'';
      };
    };

    services.nginx.virtualHosts."gts.fedi.thotep.net" = {
      listen = [
        {
          addr = "0.0.0.0";
          port = 8080;
          ssl = false;
        }
      ];

      locations."/" = {
        proxyPass = "http://gotosocial:8080";
        proxyWebsockets = true;
        extraConfig = ''
          set_real_ip_from 10.64.0.0/24;

          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $remote_addr;
          proxy_set_header X-Forwarded-Proto $scheme;
        '';
      };
    };

    services.nginx.virtualHosts."don.fedi.thotep.net" = {
      listen = [
        {
          addr = "0.0.0.0";
          port = 8080;
          ssl = false;
        }
      ];

      locations."/" = {
        proxyPass = "http://mastodon:8080";
        proxyWebsockets = true;
        extraConfig = ''
          set_real_ip_from 10.64.0.0/24;

          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $remote_addr;
          proxy_set_header X-Forwarded-Proto https;
        '';
      };
    };
  };
}
