# drydock (yetidevworks/drydock): live TUI dashboard over a fleet of git repos
# — uncommitted, unpushed, and unreleased state at a glance. Not in nixpkgs
# (verified by full-tree `nix search`) and upstream ships no flake; vendored
# from the release tag with buildRustPackage.
{ pkgs, lib }:

pkgs.rustPlatform.buildRustPackage rec {
  pname = "drydock";
  version = "1.4.3";

  src = pkgs.fetchFromGitHub {
    owner = "yetidevworks";
    repo = "drydock";
    tag = "v${version}";
    hash = "sha256-k4+g8NM7X2QYl8qkugE6lKbO29FePQs3gBJNYjcpsCQ=";
  };

  cargoHash = "sha256-anSf7pH7M6io1egH4gQ0D/9YQby/4XM/Ei02Ak9819E=";

  nativeBuildInputs = [
    pkgs.git # tests shell out to git
    pkgs.makeWrapper
  ];

  postFixup = ''
    wrapProgram $out/bin/drydock --prefix PATH : ${lib.makeBinPath [ pkgs.git ]}
  '';

  # Skip the single inotify timing test that times out in the build sandbox;
  # the other 183 tests stay enabled.
  checkFlags = [ "--skip watch::tests::a_real_edit_reaches_the_callback" ];

  meta = {
    description = "Live dashboard for a fleet of git repos: what's uncommitted, unpushed, and unreleased";
    homepage = "https://github.com/yetidevworks/drydock";
    license = lib.licenses.mit;
    mainProgram = "drydock";
  };
}
