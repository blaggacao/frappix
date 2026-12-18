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
    appSources.print-designer
    // {
      yarnHash = "sha256-m6NYe84aJMos8ilSlLi62HxfTLWEBRRMS1U3lqQ/+XM=";
    }
  );
  inherit (appSources.print-designer) passthru;

  nativeBuildInputs = [
    pythonRelaxDepsHook
    flit-core
  ];

  propagatedBuildInputs = with python.pkgs; [
    pyqrcode
    pypng
    python-barcode
  ];

  pythonRelaxDeps = [
    # - pypng~=0.20220715.0 not satisfied by version 0.20250521.0
    "pypng"
    # - python-barcode~=0.15.1 not satisfied by version 0.16.1
    "python-barcode"
  ];

  # would require frappe, but since frappe is almost certainly customized,
  # we don't include it here / TODO: decide if we may actually add it?
  # pythonImportsCheck = ["erpnext"];

  meta = with lib; {
    description = "Frappe App to Design Print Formats using interactive UI.";
    homepage = "https://github.com/frappe/print_designer";
    license = licenses.agpl3Only;
    maintainers = with maintainers; [ blaggacao ];
  };
}
