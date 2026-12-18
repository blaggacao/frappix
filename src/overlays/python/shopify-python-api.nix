{
  lib,
  buildPythonPackage,
  pythonRelaxDepsHook,
  fetchFromGitHub,
  setuptools,
  wheel,
  pyjwt,
  pyyaml,
  six,
  pyactiveresource,
  mock,
}:
buildPythonPackage rec {
  pname = "shopify-python-api";
  version = "12.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Shopify";
    repo = "shopify_python_api";
    rev = "a5a86d8fbac7a915bba7ea6b5303b588737f34b1";
    hash = "sha256-6ZyhllXpyc80Os1iOrbvY1MzOTe4uko5P0Ssq9Wo8oc=";
  };

  nativeBuildInputs = [
    pythonRelaxDepsHook
    setuptools
    wheel
  ];

  nativeCheckInputs = [
    mock
  ];

  propagatedBuildInputs = [
    setuptools
    pyjwt
    pyyaml
    six
    pyactiveresource
  ];

  pythonRelaxDeps = [
    # "PyYAML"
  ];

  pythonImportsCheck = [ "shopify" ];
  doCheck = false;

  # upstream metadata name is "ShopifyAPI", not the derivation pname
  dontCheckPythonMetadata = true;

  meta = with lib; {
    description = "ShopifyAPI library allows Python developers to programmatically access the admin section of stores";
    homepage = "https://github.com/Shopify/shopify_python_api";
    changelog = "https://github.com/Shopify/shopify_python_api/blob/${src.rev}/CHANGELOG";
    license = licenses.mit;
    maintainers = with maintainers; [ ];
  };
}
