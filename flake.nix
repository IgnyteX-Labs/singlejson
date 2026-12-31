{
  description = "singlejson is a python library allowing you to load and save json files as a global object";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      # pinned python version to build / verify against.
      pythonVersion = "3.14";
      pythonAttr = "python${builtins.replaceStrings [ "." ] [ "" ] pythonVersion}";

      devShellFor =
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        pkgs.mkShellNoCC {
          # pure python, no C compiler needed.
          # native binaries (uv, ruff) come from nix,
          # the rest is uv managed
          packages = [
            pkgs.${pythonAttr}
            pkgs.uv
            pkgs.ruff
          ];

          env = {
            UV_PYTHON_DOWNLOADS = "never";
            # pin uv to nix python interpreter
            UV_PYTHON = "${pkgs.${pythonAttr}.interpreter}";
          };
        };
    in
    {
      devShells = nixpkgs.lib.genAttrs systems (system: {
        default = devShellFor system;
      });
    };
}
