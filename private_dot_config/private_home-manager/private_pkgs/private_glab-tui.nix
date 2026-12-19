# glab-tui (rcieri/glab-tui): TUI for GitLab/GitHub. Not in the pinned
# nixpkgs, so vendored from the nixpkgs master definition.
{ pkgs, lib }:

pkgs.rustPlatform.buildRustPackage rec {
  pname = "glab-tui";
  version = "0.9.1";

  src = pkgs.fetchFromGitHub {
    owner = "rcieri";
    repo = "glab-tui";
    tag = "v${version}";
    hash = "sha256-F8uBKQSSOMCWc2zahFbOdLculEJ4g80kLVj9y0JrPOM=";
  };

  cargoHash = "sha256-Yev+34z2bTSXxspUn+vyEqyz2Yz+XulBrXG6avaI5bM=";

  nativeBuildInputs = [ pkgs.makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/glab-tui \
      --prefix PATH : ${lib.makeBinPath [ pkgs.glab pkgs.gh ]}
  '';

  checkFlags = [
    "--skip=pagination::test_pagination_custom_per_endpoint"
    "--skip=pagination::test_pagination_empty_response"
    "--skip=pagination::test_pagination_fallback_invalid"
    "--skip=pagination::test_pagination_large_limit"
    "--skip=pagination::test_pagination_max_bounds"
    "--skip=pagination::test_pagination_negative"
    "--skip=pagination::test_pagination_normal_limit"
    "--skip=pagination::test_pagination_single_item"
    "--skip=pagination::test_pagination_small_limit"
    "--skip=pagination::test_pagination_zero"
  ];

  meta = {
    description = "Terminal user interface for GitLab/GitHub";
    homepage = "https://github.com/rcieri/glab-tui";
    changelog = "https://github.com/rcieri/glab-tui/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "glab-tui";
    platforms = lib.platforms.linux;
  };
}
