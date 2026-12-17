{
  lib,
  stdenvNoCC,
  bashNonInteractive,
  jq,
  flock,
  gh,
  shellcheck-minimal,
}:
stdenvNoCC.mkDerivation {
  pname = "gh-nixpkgs-rand";
  version = "0.1.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = builtins.path {
    name = "gh-nixpkgs-rand-src";
    path = ./.;
    # Trivial changes to this file shouldn't change the output.
    filter = (path: type: baseNameOf path != "package.nix");
  };

  installPhase = ''
    runHook preInstall

    install -D gh-nixpkgs-rand.sh "$out"/bin/gh-nixpkgs-rand
    install -D -m644 -t"$out"/lib updates.jq display.jq

    runHook postInstall
  '';

  buildInputs = [ bashNonInteractive ];

  preFixup =
    let
      runtimePath = lib.makeBinPath [
        jq
        flock
        gh
      ];
    in
    ''
      substituteInPlace "$out"/bin/gh-nixpkgs-rand \
          --replace-fail $'\nexport PATH\n' $'\nexport PATH="''${PATH:+"$PATH":}"${lib.escapeShellArg runtimePath}\n' \
          --replace-fail ./updates.jq "$out"/lib/updates.jq \
          --replace-fail ./display.jq "$out"/lib/display.jq
    '';

  doInstallCheck = true;
  installCheckPhase =
    let
      doShellCheck = lib.meta.availableOn stdenvNoCC.buildPlatform shellcheck-minimal.compiler;
      extraShellChecks = [
        "check-extra-masked-returns"
        "check-set-e-suppressed"
        "deprecate-which"
        "require-double-brackets"
        "quote-safe-variables"
      ];
    in
    ''
      runHook preInstallCheck
      ${stdenvNoCC.shellDryRun} "$out"/bin/gh-nixpkgs-rand
    ''
    + lib.optionalString doShellCheck ''
      ${lib.getExe shellcheck-minimal} \
          --enable ${lib.concatStringsSep "," extraShellChecks} \
          --exclude SC2016 \
          "$out"/bin/gh-nixpkgs-rand
    ''
    + ''
      runHook postInstallCheck
    '';
}
