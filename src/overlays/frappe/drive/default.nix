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
  fetchNpmDeps,
  nodejs,
  npmHooks,
  yarn,
}: let
  src = applyPatches {
    inherit (appSources.drive) src;
    # vite.config.js derives the output folder from the name of the parent
    # folder, i.e. it expects the app to be checked out as `drive`
    name = "drive";
    patches = [
      ./0000-build-socket-port-is-reverse-proxied.patch
    ];
  };
  inherit (appSources.drive) version;

  # Upstream only locks the frontend, with npm (`frontend/package-lock.json`).
  frontend = stdenv.mkDerivation {
    pname = "drive-frontend";
    inherit src version;

    npmDeps = fetchNpmDeps {
      src = "${src}/frontend";
      hash = "sha256-DuAFuO4PDAys4p5QCX7Yq2510efscvwqv7eiaOWX2cY=";
    };
    npmRoot = "frontend";
    # pdfjs-dist's optional `canvas` would compile a native addon; the browser
    # bundle doesn't need it
    npmRebuildFlags = ["--ignore-scripts"];

    nativeBuildInputs = [
      nodejs
      npmHooks.npmConfigHook
      yarn # the `build` script calls `yarn copy-html-entry`
    ];

    buildPhase = ''
      runHook preBuild

      cd frontend
      npm run build

      runHook postBuild
    '';

    # vite writes into `../drive/public/frontend` and `../drive/www/drive.html`
    installPhase = ''
      runHook preInstall

      mkdir -p $out/public $out/www
      cp -R ../drive/public/frontend $out/public/frontend
      cp ../drive/www/drive.html $out/www/drive.html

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
      pname = "drive_";
      inherit src version;
      installPhase = ''
        mkdir $out
        cp -R . $out
        cp -R ${frontend}/public/frontend $out/drive/public/frontend
        cp ${frontend}/www/drive.html $out/drive/www/drive.html
      '';
    };
    inherit (appSources.drive) passthru;

    nativeBuildInputs = [
      pythonRelaxDepsHook
      flit-core
    ];

    propagatedBuildInputs = with python.pkgs; [
      pillow
      opencv4 # opencv-python-headless
      python-magic
    ];

    pythonRelaxDeps = [
      "pillow"
    ];
    pythonRemoveDeps = [
      "opencv-python-headless"
    ];

    # would require frappe, but since frappe is almost certainly customized,
    # we don't include it here / TODO: decide if we may actually add it?
    # pythonImportsCheck = ["erpnext"];

    meta = with lib; {
      description = "An easy to use, document sharing and management solution.";
      homepage = "https://github.com/frappe/drive";
      license = licenses.agpl3Only;
      maintainers = with maintainers; [blaggacao];
    };
  }
