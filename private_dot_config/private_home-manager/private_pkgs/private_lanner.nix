# lanner (Konakonai/lanner): GTK4/libadwaita dashboard for AI coding agent
# token usage and cost. Not in the pinned nixpkgs, so vendored from the
# upstream release tag's nix/package.nix.
{ pkgs, lib }:

pkgs.rustPackages_1_98.rustPlatform.buildRustPackage rec {
  pname = "lanner";
  version = "0.2.1";

  src = pkgs.fetchFromGitHub {
    owner = "Konakonai";
    repo = "lanner";
    tag = "v${version}";
    hash = "sha256-5reF7mRL3tcwiVFrzVW6EeCYwMG9rHv8o72K21fgRl4=";
  };

  cargoHash = "sha256-EP9SRe1e201bxpgQuX0OkHXeAppLxJDCuvO6ntsKX30=";

  strictDeps = true;

  nativeBuildInputs = [
    pkgs.pkg-config
    pkgs.wrapGAppsHook4
  ];

  buildInputs = [
    pkgs.gtk4
    pkgs.libadwaita
    pkgs.sqlite
  ];

  postInstall = ''
    install -Dm644 data/io.github.konakonai.Lanner.desktop -t "$out/share/applications"
    install -Dm644 data/io.github.konakonai.Lanner.metainfo.xml -t "$out/share/metainfo"
    install -Dm644 data/io.github.konakonai.Lanner.svg -t "$out/share/icons/hicolor/scalable/apps"
  '';

  meta = {
    description = "Usage, cost and speed of AI coding agents";
    homepage = "https://github.com/Konakonai/lanner";
    changelog = "https://github.com/Konakonai/lanner/blob/main/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    mainProgram = "lanner";
    platforms = lib.platforms.linux;
  };
}
