let
  inherit ((builtins.fromJSON (builtins.readFile ./flake.lock)).nodes.flake-compat.locked)
    owner
    repo
    rev
    narHash
    ;
  flake-compat = fetchTarball {
    url = "https://github.com/${owner}/${repo}/archive/${rev}.tar.gz";
    sha256 = narHash;
  };
in
(import flake-compat { src = ./.; }).outputs.legacyPackages.x86_64-linux
