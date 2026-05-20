{
  runCommand,

  stdenv,

  buildGo125Module,
  yarnConfigHook,
  yarnBuildHook,
  fetchYarnDeps,

  nodejs,

  version,
  src,
  yarnHash,
}:
let
  assets = runCommand "web" { } ''
    mkdir -p $out/
    cp -r ${src}/web/source/* $out/
  '';

  web = stdenv.mkDerivation (_: {
    pname = "gotosocial-web";
    inherit version;
    src = assets;

    nativeBuildInputs = [
      yarnConfigHook
      yarnBuildHook
      nodejs
    ];

    offlineCache = fetchYarnDeps {
      yarnLock = assets + "/yarn.lock";
      hash = yarnHash;
    };

    buildPhase = ''
      runHook preBuild

      yarn --offline --frozen-lockfile install
      node node_modules/.bin/ts-patch install
      yarn --offline build

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/share/gotosocial/web
      cp -r ${src}/web/template $out/share/gotosocial/web/template
      cp -r ${src}/web/assets $out/share/gotosocial/web/assets

      chmod -R +w $out/share/gotosocial/web/assets
      cp -r ../assets/dist/ $out/share/gotosocial/web/assets/dist

      runHook postInstall
    '';
  });

in
buildGo125Module rec {
  pname = "gotosocial";
  inherit version;
  inherit src;

  vendorHash = null;

  buildInputs = [ web ];

  subPackages = [
    "cmd/gotosocial"
    "cmd/process-emoji"
    "cmd/process-media"
  ];

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${version}"
  ];

  tags = [
    "netgo"
    "nomsgpack"
    "nootel"
    "nopostgres"
    "osusergo"
    "static_build"
    "timetzdata"
  ];

  postInstall = ''
    cp -r ${web}/share $out/
  '';
}
