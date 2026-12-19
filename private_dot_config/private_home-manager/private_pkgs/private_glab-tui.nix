# glab-tui (rcieri/glab-tui): TUI for GitLab/GitHub. Not in the pinned
# nixpkgs, so vendored from the nixpkgs master definition.
{ pkgs, lib }:

pkgs.rustPlatform.buildRustPackage rec {
  pname = "glab-tui";
  version = "0.10.0";

  src = pkgs.fetchFromGitHub {
    owner = "rcieri";
    repo = "glab-tui";
    tag = "v${version}";
    hash = "sha256-9NwXVgQi2gNMac9qxcXg2bt1JXi83Xr6lHBUz5A5f7w=";
  };

  cargoHash = "sha256-r8L4i2ZHhaktPHVWE0VWWUNmzXJ2M7fOLwdAYJkKd5w=";

  nativeBuildInputs = [
    pkgs.makeWrapper
    pkgs.git
  ];

  postPatch = ''
    chmod +x tests/mocks/*
    patchShebangs tests/mocks
  '';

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
