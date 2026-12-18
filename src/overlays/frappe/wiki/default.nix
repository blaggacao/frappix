{
  appSources,
  lib,
  buildPythonPackage,
  pythonRelaxDepsHook,
  flit-core,
  extractFrappeMeta,
  mkAssets,
}:
buildPythonPackage rec {
  inherit (extractFrappeMeta src)
    format
    ; # We can't extract anything other than format because pyproject.toml does not have the information

  pname = "wiki";
  version = "3.x-dev";

  src = mkAssets (
    appSources.wiki
    // {
      yarnHash = "sha256-6AFwRgk1Cl3etfj8cYeh8xEtAKl2WKnsGPZN1f7hK0o=";
    }
  );
  inherit (appSources.wiki) passthru;

  nativeBuildInputs = [
    pythonRelaxDepsHook
    flit-core
  ];

  meta = with lib; {
    description = "Modern, Feature-Rich Wiki Application";
    homepage = "https://github.com/frappe/wiki";
    license = licenses.mit;
    maintainers = with maintainers; [ minion3665 ];
  };
}
