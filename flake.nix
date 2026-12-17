{
  description = "Select a random open issue or pull request in the GitHub Nixpkgs repository";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs = { nixpkgs, self }: {
    packages = builtins.mapAttrs (system: pkgs: {
      gh-nixpkgs-cli = import ./. { inherit pkgs; };
      default = self.packages.${system}.gh-nixpkgs-cli;
    }) nixpkgs.legacyPackages;

    # The only check is whether the package builds.
    checks = self.packages;

    overlays.default = final: prev: { gh-nixpkgs-cli = import ./. { pkgs = final; }; };

    formatter = builtins.mapAttrs (system: pkgs: pkgs.nixfmt-tree) nixpkgs.legacyPackages;
  };
}
