_: pkgs:
let
  require = path: args: pkgs.callPackage (import path) args;
in
{
  gotosocial-git = require ./gotosocial {
    src = ../src/gotosocial;
    version = "git";
    yarnHash = "sha256-rfZxslIEoOTufENIvk8Eq5wzdD3rUpUP3wrMjmLH44k=";
  };
}
