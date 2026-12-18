{
  appSources,
  lib,
  buildPythonPackage,
  pythonRelaxDepsHook,
  flit-core,
  python,
  extractFrappeMeta,
  mkAssets,
}:
buildPythonPackage rec {
  inherit (extractFrappeMeta src)
    pname
    version
    format
    ;

  src = mkAssets (
    appSources.raven
    // {
      yarnHash = "sha256-+HsZLOhCZA5ZiNVvkO33Ib9BWTShkCJRVoiEgbT3t8A=";
    }
  );
  inherit (appSources.raven) passthru;

  nativeBuildInputs = [
    pythonRelaxDepsHook
    flit-core
  ];

  propagatedBuildInputs = with python.pkgs; [
    linkpreview
    openai
  ];

  # pythonRemoveDeps = [
  #   "rembg" # TODO: package
  # ];

  # pythonImportsCheck = ["gameplan"];

  meta = with lib; {
    description = "Simple, open source team messaging platform";
    homepage = "https://github.com/The-Commit-Company/Raven";
    license = licenses.agpl3Only;
    maintainers = with maintainers; [ blaggacao ];
  };
}
