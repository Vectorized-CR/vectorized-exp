let
  nixpkgs = fetchTarball {
    url = "https://releases.nixos.org/nixos/25.11/nixos-25.11.4657.1cd347bf3355/nixexprs.tar.xz";
    sha256 = "sha256-O2rv+3nFinYI/bPcldqotnVI+5frRStyCfAXAG/q6bg=";
  };
in

with import nixpkgs { };

(mkShell.override { inherit (llvmPackages_19) stdenv; }) {
  packages = [
    mpfr.dev
    gnumake

    (rstudioWrapper.override {
      packages = with rPackages; [
        ggplot2
        ggpmisc
        dplyr
        tidyr
        knitr
        patchwork
      ];
    })
  ];

  env.RSTUDIO_WD = toString ./.;

  shellHook = "unset NIX_ENFORCE_NO_NATIVE";
}
