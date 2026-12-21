{
  appSources,
  lib,
  buildPythonPackage,
  pythonRelaxDepsHook,
  flit-core,
  python,
  extractFrappeMeta,
  applyPatches,
  stdenv,
  fetchYarnDeps,
  nodejs,
  yarnConfigHook,
}: let
  src = applyPatches {
    inherit (appSources.gameplan) src;
    name = "patched-gameplan";
    patches = [
      ./0000-build-socket-port-is-reverse-proxied.patch
      ./0001-fix-redis-py-renamed-indexDefinition.patch
    ];
  };
  inherit (appSources.gameplan) version;

  # The root yarn.lock is empty (upstream installs the frontend from a root
  # `postinstall` script), so the node dependencies are those of `frontend/`.
  frontend = stdenv.mkDerivation {
    pname = "gameplan-frontend";
    inherit src version;

    # not `sourceRoot`: that leaves the sibling `gameplan/` read-only, but
    # vite writes into `../gameplan/public/frontend` and `../gameplan/www/g.html`
    preConfigure = ''
      cd frontend
    '';

    yarnOfflineCache = fetchYarnDeps {
      yarnLock = "${src}/frontend/yarn.lock";
      hash = "sha256-1x5Nm8VksrjRoYdgsv9BWRSrRf5K8SADhrY5c8w+MLE=";
    };

    nativeBuildInputs = [
      nodejs
      yarnConfigHook
    ];

    buildPhase = ''
      runHook preBuild

      npm run build

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/public $out/www
      cp -R ../gameplan/public/frontend $out/public/frontend
      cp ../gameplan/www/g.html $out/www/g.html

      runHook postInstall
    '';
  };
in
  buildPythonPackage {
    inherit
      (extractFrappeMeta src)
      pname
      version
      format
      ;

    src = stdenv.mkDerivation {
      pname = "gameplan_";
      inherit src version;
      installPhase = ''
        mkdir $out
        cp -R . $out
        cp -R ${frontend}/public/frontend $out/gameplan/public/frontend
        cp ${frontend}/www/g.html $out/gameplan/www/g.html
      '';
    };
    inherit (appSources.gameplan) passthru;

    nativeBuildInputs = [
      pythonRelaxDepsHook
      flit-core
    ];

    propagatedBuildInputs = with python.pkgs; [
      rembg
    ];

    # exact pins; both are only used through rembg
    pythonRelaxDeps = [
      "numpy"
      "onnxruntime"
    ];

    pythonRemoveDeps = [
      "rembg" # TODO: package
    ];

    # pythonImportsCheck = ["gameplan"];

    meta = with lib; {
      description = "Delightful, open-source, work communication tool for remote teams";
      homepage = "https://github.com/frappe/gameplan";
      license = licenses.agpl3Only;
      maintainers = with maintainers; [blaggacao];
    };
  }
