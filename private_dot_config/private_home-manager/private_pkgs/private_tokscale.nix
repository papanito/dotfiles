# tokscale (junhoyeo/tokscale): CLI/TUI for tracking AI coding agent token
# usage and cost. Not in the pinned nixpkgs, so vendored from the nixpkgs
# master definition updated to the latest release.
{ pkgs, lib }:

pkgs.rustPackages_1_98.rustPlatform.buildRustPackage rec {
  pname = "tokscale";
  version = "4.26.1";

  src = pkgs.fetchFromGitHub {
    owner = "junhoyeo";
    repo = "tokscale";
    tag = "v${version}";
    hash = "sha256-23ORePnjVlaAzL4uU62o0HWhY+0AY+TUG2O1y2ayRs8=";
  };

  cargoHash = "sha256-M7CINwAAAoP488jxrZAMp7FodClduj0t9Qo4uhWdxdM=";

  # The release test profile compiles dozens of LTO integration binaries.
  doCheck = false;

  nativeBuildInputs = [ pkgs.pkg-config ];

  buildInputs = [
    pkgs.openssl
    pkgs.sqlite
    pkgs.zstd
  ];

  env.OPENSSL_NO_VENDOR = true;

  checkFlags = [
    # Tries to make network requests to other hosts
    "--skip=test_graph_single_day_filter_uses_local_timezone_boundaries"
    "--skip=test_pricing_command_json"
    "--skip=test_pricing_command_success"
    "--skip=test_pricing_command_with_provider"

    # chrono reads /usr/share/zoneinfo (ignores TZDIR), which the sandbox lacks
    "--skip=test_auto_pinning_never_overwrites_a_settings_file_it_could_not_read"
    "--skip=test_auto_pinning_recovers_from_a_bucket_timezone_that_names_no_zone"
    "--skip=test_first_run_pins_the_host_timezone_without_changing_its_own_output"
    "--skip=test_submit_dry_run_preserves_local_date_ahead_of_utc"
    "--skip=test_unpinned_first_scan_still_buckets_by_the_host_timezone"
  ];

  meta = {
    description = "CLI tool for tracking token usage from AI coding agents";
    homepage = "https://github.com/junhoyeo/tokscale";
    changelog = "https://github.com/junhoyeo/tokscale/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "tokscale";
    platforms = lib.platforms.linux;
  };
}
