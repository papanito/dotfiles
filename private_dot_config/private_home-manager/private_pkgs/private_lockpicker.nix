# Lockpicker (sstendahl/Lockpicker): GNOME front-end for hashcat. Not in
# nixpkgs, so vendored from the Codeberg release tarball.
{ pkgs, lib }:

let
  python = pkgs.python3.withPackages (ps: [ ps.pygobject3 ]);
in
pkgs.stdenv.mkDerivation rec {
  pname = "lockpicker";
  version = "1.5.1";

  src = pkgs.fetchurl {
    url = "https://codeberg.org/sstendahl/Lockpicker/archive/v${version}.tar.gz";
    hash = "sha256-uWj0Tgm8i11uWXwSbVp6UtHRMYwP3NdLWQKzsP8AY9w=";
  };

  nativeBuildInputs = [
    pkgs.meson
    pkgs.ninja
    pkgs.pkg-config
    pkgs.gettext
    pkgs.blueprint-compiler
    pkgs.desktop-file-utils
    pkgs.wrapGAppsHook4
  ];

  buildInputs = [
    python
    pkgs.gtk4
    pkgs.libadwaita
    pkgs.glib
    pkgs.hashcat
  ];

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath [ pkgs.hashcat ]}
    )
  '';

  meta = {
    description = "GNOME front-end for hashcat password recovery";
    homepage = "https://codeberg.org/sstendahl/Lockpicker";
    license = lib.licenses.gpl3Plus;
    mainProgram = "lockpicker";
    platforms = lib.platforms.linux;
  };
}
