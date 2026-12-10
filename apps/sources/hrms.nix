rec {
  pname = "hrms";
  version = "v15.64.12";
  meta = {
    url = "https://github.com/frappe/hrms/releases/tag/v15.64.12";
    description = "Sources for hrms (v15.64.12)";
  };
  src = builtins.fetchTree {
    type = "git";
    url = "https://github.com/frappe/hrms.git";
    submodules = true;
    allRefs = true;
    narHash = "sha256-jjHJJNYHJqtIH5oC/IOZyt4GdDiieQP89V5v1tEVwbE=";
    rev = "845a2c4e500a1a500552591cd1acfa043f5830c2";
  };
  passthru = builtins.fromJSON ''{}'';
}
