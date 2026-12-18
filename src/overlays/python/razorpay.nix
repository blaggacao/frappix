{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  requests,
  responses,
}:
buildPythonPackage rec {
  pname = "razorpay-python";
  version = "2.0.1";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "razorpay";
    repo = "razorpay-python";
    rev = "8960507a29854c8a484d130139179c2429c2f45c";
    hash = "sha256-S32S1Iq7kKklnlTZp3F8JcIazvthEJNnfv5pwc4YPQ0=";
  };

  propagatedBuildInputs = [
    requests
  ];

  pythonImportsCheck = [ "razorpay" ];

  nativeCheckInputs = [
    responses
  ];

  meta = with lib; {
    description = "Razorpay Python SDK";
    homepage = "https://github.com/razorpay/razorpay-python.git";
    changelog = "https://github.com/razorpay/razorpay-python/blob/${src.rev}/CHANGELOG.md";
    license = licenses.mit;
    maintainers = with maintainers; [ ];
  };
}
