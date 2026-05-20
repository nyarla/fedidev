{
  project.name = "fedi";
  host.uid = 1000;

  services =
    let
      common =
        { lib, ... }:
        {
          service = {
            useHostStore = true;
            ports = [
              "21515:8080"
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
        ];
    };
}
