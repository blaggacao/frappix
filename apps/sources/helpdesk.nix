{
  pname = "helpdesk";
  version = "v15.3.0";
  meta = {
    url = "https://github.com/frappe/helpdesk/releases/tag/v15.3.0";
    description = "Sources for helpdesk (v15.3.0)";
  };
  src = builtins.fetchTree {
    type = "github";
    owner = "frappe";
    repo = "helpdesk";
    narHash = "sha256-pKCL2t3IAb9karn2oYnHLp5vHyNP8Dzlna2AeqaQhoc=";
    rev = "c7ea71d7edd79ce8fd217c01e8cf4fd6b286972f";
  };
  passthru = builtins.fromJSON "{}";
}
