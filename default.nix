{ lib ? import <nixpkgs/lib>, pkgs ? import <nixpkgs> { } }:
lib.packagesFromDirectoryRecursive {
  inherit (pkgs) callPackage newScope;
  directory = ./pkgs;
}
