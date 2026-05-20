_: {
  service = {
    useHostStore = true;
    ports = [
      "21515:8080"
    ];
  };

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
  };
}
