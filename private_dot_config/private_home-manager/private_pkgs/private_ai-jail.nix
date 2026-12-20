# ai-jail (akitaonrails/ai-jail): bubblewrap sandbox for running AI coding
# agents under constrained launches. Not in the pinned nixpkgs; vendored from
# the release tag, mirroring the packaging from the upstream flake. Its
# rust-toolchain.toml asks for 1.97, and the pinned nixpkgs default rustc is
# older, so build with the 1.98 rust packages the repo already uses.
{ pkgs, lib }:

pkgs.rustPackages_1_98.rustPlatform.buildRustPackage rec {
  pname = "ai-jail";
  version = "3.10.0";

  src = pkgs.fetchFromGitHub {
    owner = "akitaonrails";
    repo = "ai-jail";
    tag = "v${version}";
    hash = "sha256-Hqc4xn+w4HV7mMxtX25fYSpnQ5I1VW5ljVBaI2rqpZQ=";
  };

  cargoHash = "sha256-b1879rhEV+WnHsggCf6tpvwbVu6W2uZ7MMLAheaAK6c=";

  nativeBuildInputs = [
    pkgs.makeWrapper
    pkgs.bubblewrap
  ];

  # Integration tests drive fixture traffic with curl and exercise the real
  # Git credential helper; they need a writable HOME (builder uses
  # /homeless-shelter).
  nativeCheckInputs = [
    pkgs.curl
    pkgs.git
    pkgs.writableTmpDirAsHomeHook
  ];

  BWRAP_BIN = "${pkgs.bubblewrap}/bin/bwrap";

  # Strip /nix/store paths from the binary per upstream packaging (they would
  # otherwise drag the build toolchain in as a runtime dependency).
  RUSTFLAGS = "--remap-path-prefix=${builtins.storeDir}=/build";

  postFixup = ''
    wrapProgram "$out/bin/ai-jail" \
      --set BWRAP_BIN "${pkgs.bubblewrap}/bin/bwrap"
  '';

  meta = {
    description = "Multi-OS sandbox to run AI agents with better constraints";
    homepage = "https://github.com/akitaonrails/ai-jail";
    license = lib.licenses.gpl3Only;
    mainProgram = "ai-jail";
  };
}
