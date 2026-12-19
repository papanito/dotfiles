# codeburn (getagentseal/codeburn): terminal dashboard for AI coding token/cost
# stats. Not in nixpkgs (only `codebuff` exists), so vendored here.
#
# The published npm tarball carries the prebuilt dist/ (CLI, parse worker and
# the bundled web dashboard under dist/dash). Building from the GitHub tag
# instead would need a second, nested `npm ci` inside dash/ for that dashboard,
# so the tarball's artifacts are installed over the locked runtime deps.
#
# Bump: change `version`, then recompute all three fixed-output hashes.
#   src          -> nix flake prefetch --json github:getagentseal/codeburn/v<version>
#   npmDepsHash  -> nix run nixpkgs#prefetch-npm-deps -- package-lock.json
#   distTarball  -> nix store prefetch-file --json https://registry.npmjs.org/codeburn/-/codeburn-<version>.tgz
{ pkgs, lib }:

pkgs.buildNpmPackage rec {
  pname = "codeburn";
  version = "0.9.29";

  src = pkgs.fetchFromGitHub {
    owner = "getagentseal";
    repo = "codeburn";
    tag = "v${version}";
    hash = "sha256-ErRuibxE+n7yxTdcJ/6KiGOhV83s1CcH9P33nJI5/Uw=";
  };

  npmDepsHash = "sha256-6wpzlGENp8TDGUB0xVBSgJ6+pemN/4S1wokC1yg035Y=";

  distTarball = pkgs.fetchurl {
    url = "https://registry.npmjs.org/codeburn/-/codeburn-${version}.tgz";
    hash = "sha256-esUmgRDNjfXhBT5QglVPHFb6OpjFsFXbbC42MRN7el0=";
  };

  dontNpmBuild = true;
  dontNpmRebuild = true;
  npmInstallFlags = [ "--omit=dev" ];

  nativeBuildInputs = [ pkgs.makeWrapper ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/codeburn $out/bin
    tar -xzf ${distTarball} -C $out/lib/codeburn --strip-components=1 \
      package/dist package/package.json package/LICENSE package/THIRD_PARTY_NOTICES.md
    cp -r node_modules $out/lib/codeburn/node_modules

    makeWrapper ${pkgs.nodejs}/bin/node $out/bin/codeburn \
      --add-flags $out/lib/codeburn/dist/cli.js

    runHook postInstall
  '';

  meta = {
    description = "See where your AI coding tokens go - by task, tool, model, and project";
    homepage = "https://github.com/getagentseal/codeburn";
    license = lib.licenses.mit;
    mainProgram = "codeburn";
    platforms = lib.platforms.unix;
  };
}
