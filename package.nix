{
  lib,
  stdenvNoCC,
  bashNonInteractive,
  jq,
  flock,
  coreutils,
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
    # Only include the files that are actually relevant.
    #
    # I'd prefer to put the files I care about in a subdirectory, but
    # interpreted GitHub plugins don't get recognised as such if the executable
    # isn't in the root of the repository.
    filter = (
      path: type:
      builtins.elem (baseNameOf path) [
        "gh-nixpkgs-rand"
        "updates.jq"
        "display.jq"
      ]
    );
  };

  installPhase = ''
    runHook preInstall

    install -D -m755 -t"$out"/bin gh-nixpkgs-rand
    install -D -m644 -t"$out"/lib updates.jq display.jq

    runHook postInstall
  '';

  buildInputs = [ bashNonInteractive ];

  preFixup =
    let
      runtimePath = lib.makeBinPath [
        jq
        flock
        coreutils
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
        "add-default-case"
        "avoid-negated-conditions"
        "check-extra-masked-returns"
        "check-set-e-suppressed"
        "check-unassigned-uppercase"
        "deprecate-which"
        "quote-safe-variables"
        "require-double-brackets"
        "useless-use-of-cat"
      ];
    in
    ''
      runHook preInstallCheck
      ${stdenvNoCC.shellDryRun} "$out"/bin/gh-nixpkgs-rand
    ''
    + lib.optionalString doShellCheck ''
      ${lib.getExe shellcheck-minimal} \
          --enable ${lib.concatStringsSep "," extraShellChecks} \
          "$out"/bin/gh-nixpkgs-rand
    ''
    + ''
      runHook postInstallCheck
    '';

  meta = {
    description = "Select a random open issue or pull request in the GitHub Nixpkgs repository";
    homepage = "https://github.com/me-and/gh-nixpkgs-rand";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.me-and ];
    mainProgram = "gh-nixpkgs-rand";
  };
}
