# ghgrab (abhixdd/ghgrab): TUI to search and download files from GitHub,
# GitLab, Codeberg, Gitea and Forgejo. Vendored because nixpkgs lags upstream
# (2.3.0 vs 2.3.1) and the tool evolves with host-service support.
{ pkgs, lib }:

pkgs.rustPlatform.buildRustPackage rec {
  pname = "ghgrab";
  version = "2.3.1";

  src = pkgs.fetchFromGitHub {
    owner = "abhixdd";
    repo = "ghgrab";
    tag = "v${version}";
    hash = "sha256-/WbnpCoyu7oPTrbPro8DHFwZwT6/9tQNgKXeDpmSyEI=";
  };

  cargoHash = "sha256-3ELTmS1kyYvq8bf8sKBDucYQOX20YN5y3hH635W0pCs=";

  meta = {
    description = "Simple, pretty terminal tool to browse and download files from GitHub, GitLab, Codeberg, Gitea, and Forgejo";
    homepage = "https://github.com/abhixdd/ghgrab";
    license = lib.licenses.mit;
    mainProgram = "ghgrab";
  };
}
