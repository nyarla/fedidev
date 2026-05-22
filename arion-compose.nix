{
  project.name = "fedi";
  host.uid = 1000;

  networks."nginx" = {
    ipam.config = [
      {
        subnet = "10.64.0.0/24";
        ip_range = "10.64.0.0/24";
        gateway = "10.64.0.254";
      }
    ];
  };

  services =
    let
      common =
        { lib, ... }:
        {
          service = {
            useHostStore = true;
            networks = [
              "nginx"
            ];
          };

          nixos = {
            useSystemd = true;
            configuration = {
              boot.isContainer = true;
              boot.tmp.useTmpfs = true;

              system.stateVersion = "25.05";
              system.nssModules = lib.mkForce [ ];

              systemd.oomd.enable = false;
              services.nscd.enable = false;
            };
          };
        };
    in
    {
      nginx =
        { lib, ... }@inputs:
        lib.mkMerge [
          (common inputs)
          ((import ./config/app/nginx) inputs)
          {
            service.depends_on = [
              "gotosocial"
              "mastodon"
            ];
          }
        ];

      gotosocial =
        { pkgs, lib, ... }@inputs:
        lib.mkMerge [
          (common inputs)
          ((import ./config/app/gotosocial) inputs)
        ];

      mastodon =
        { lib, ... }@inputs:
        lib.mkMerge [
          (common inputs)
          ((import ./config/app/mastodon) inputs)
        ];
    };
}
