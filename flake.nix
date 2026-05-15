{
  description = "GDS testing and tracing";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,

    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      hostname = pkgs.lib.strings.trim (builtins.readFile /etc/hostname);
      nixosFlake = builtins.getFlake (
        builtins.unsafeDiscardStringContext (builtins.storePath "/run/booted-system/flake")
      );
      kernel = nixosFlake.outputs.nixosConfigurations.${hostname}.config.boot.kernelPackages.kernel;
    in
    {
      packages.${system} = {
        relay-repro = pkgs.callPackage ./relay-repo.nix { inherit kernel pkgs; };
      };

      formatter.${system} = pkgs.nixfmt-rfc-style;

      checks.${system}.pre-commit-check = pre-commit-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          nixfmt-rfc-style.enable = true;
          ruff.enable = true;
          ruff-format.enable = true;
        };
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          python
          pkgs.e2fsprogs
          pkgs.util-linux
        ];
        shellHook = ''
          ${self.checks.${system}.pre-commit-check.shellHook}
        '';
      };
    };
}
