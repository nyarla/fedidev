{ pkgs, ... }:
let
  config = pkgs.writeText "gotosocial.yaml" (
    builtins.toJSON {

      log-format = "json";
      log-timestamp-format = "2006-01-02T15:04:05Z07:00";

      application-name = "gotosocial-kalaclista";
      # landing-page-user = "nyarla";

      host = "gts.fedi.thotep.net";
      account-domain = "gts.fedi.thotep.net";
      protocol = "https";

      bind-address = "0.0.0.0";
      port = 8080;
      trusted-proxies = [
        "10.64.0.0/24"
        "::1"
      ];

      # database
      db-type = "sqlite";
      db-address = "/var/lib/gotosocial/db/sqlite3.db";
      db-sqlite-journal-mode = "WAL";
      db-sqlite-synchronous = "NORMAL";
      cache.memory-target = "50MiB";

      # web
      web-template-base-dir = "/usr/share/gotosocial/web/template/";
      web-asset-base-dir = "/usr/share/gotosocial/web/assets/";

      # instance
      instance-languages = [ "ja" ];
      instance-federation-spam-filter = true;

      # accounts
      accounts-registration-open = false;
      accounts-allow-custom-css = true;

      # media
      media-local-max-size = "10MiB";
      media-remote-max-size = "10MiB";

      media-emoji-remote-max-size = "200KiB";

      media-remote-cache-days = 1;

      # storage
      storage-backend = "local";
      storage-local-base-path = "/var/lib/gotosocial/data";

      # http-client
      http-client = {
        allow-ips = [ "100.64.0.0/10" ];
        timeout = "5s";
      };

      # advanced
      advanced-throttling-multiplier = 4;
      advanced-sender-multiplier = 2;

      # kalaclista
      kalaclista-accept-unauthorized-fetch = true;
      kalaclista-filter-statuses-by-datetime = [ "nyarla:24" ];
    }
  );
in
{
  image.enableRecommendedContents = true;

  service = {
    build = {
      context = "./src/gotosocial";
      dockerfile = "../../pkgs/gotosocial/Dockerfile";
    };

    capabilities = {
      SYS_ADMIN = true;
    };

    entrypoint = "/usr/bin/gotosocial";
    command = [
      "server"
      "start"
    ];

    environment = {
      GTS_CONFIG_PATH = "/etc/gotosocial.yaml";
    };

    volumes = [
      "${config}:/etc/gotosocial.yaml:ro"
      "./data/gotosocial:/var/lib/gotosocial:Z"
    ];
  };
}
