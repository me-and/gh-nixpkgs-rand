{
  pkgs ? import <nixpkgs> { },
}:
pkgs.callPackage ./gh-nixpkgs-rand/package.nix { }
