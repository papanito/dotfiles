# zeit (mrusme/zeit): command-line time tracker. Not in the pinned nixpkgs,
# so vendored from the GitHub release tag.
{ pkgs, lib }:

(pkgs.buildGoModule.override { go = pkgs.go_1_27; }) rec {
  pname = "zeit";
  version = "1.1.0";

  src = pkgs.fetchFromGitHub {
    owner = "mrusme";
    repo = "zeit";
    tag = "v${version}";
    hash = "sha256-RMQcfl3NmFIib0msjs+7b4Df5EF+0cMPnRCTMtpMrQk=";
  };

  vendorHash = "sha256-T16T2ZlkvH/OWukaCuJTK+ObOw47tBcYvtioHxjvQnw=";

  ldflags = [
    "-s"
    "-w"
    "-X" "xn--gckvb8fzb.com/zeit/runtime.Version=${version}"
    "-X" "xn--gckvb8fzb.com/zeit/runtime.Commit=${src.rev}"
  ];

  meta = {
    description = "Command-line time tracker";
    homepage = "https://github.com/mrusme/zeit";
    license = lib.licenses.unfree;
    mainProgram = "zeit";
    platforms = lib.platforms.unix;
  };
}
