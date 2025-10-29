{
  description = "EcoDash: a dev flake for the R/Shiny CO2 dashboard";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs { inherit system; config = {}; };
      rpkgs = pkgs.rPackages;

      shinyEnv = pkgs.buildEnv {
        name = "ecodash-r-shiny-env";
        paths = with pkgs; [
          pkgs.R
          rpkgs.shiny
          rpkgs.plotly
          rpkgs.dplyr
          rpkgs.readr
          rpkgs.DT
        ];
      };

    in {
      packages.ecodash = shinyEnv;

      devShell = pkgs.mkShell {
        name = "ecodash-devshell";
        buildInputs = [ shinyEnv pkgs.git pkgs.nodejs pkgs.curl ];

        shellHook = ''
          echo "\nWelcome to the EcoDash dev shell. Run the app with:\n  R -e 'shiny::runApp("./EcoDash")'\n"
        '';
      };

      # Small `nix run`-style wrapper to start the app
      apps.x86_64-linux.ecodash = {
        type = "app";
        program = [ "${pkgs.bash}/bin/bash" "-lc" "R -e 'shiny::runApp(\"./EcoDash\")'" ];
      };
    });
}

