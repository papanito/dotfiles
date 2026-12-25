{
  pkgs,
  lib,
  config,
  home_attrs,
  security,
  inputs,
  ...
}:
let
  # Keyguard's built-in SSH agent (its `ssh_agent` setting) listens on
  # $XDG_RUNTIME_DIR/keyguard-ssh-agent.sock while the app runs. environment.d
  # does no variable expansion, so the runtime path is spelled out (uid 1000 on
  # this host; `home.uid` evaluates to null here). Bitwarden desktop used to
  # inject its own path at runtime via `systemctl --user set-environment`.
  sshAgentSocket = "/run/user/1000/keyguard-ssh-agent.sock";

  # Vendored packages (upstream has no Nix packaging) live in ./pkgs/<name>.nix,
  # one `{ pkgs, lib }: <package>` function per file — see pkgs/AGENTS.md for
  # the contracts and bump recipes.
  keyguard-latest = import ./pkgs/keyguard.nix { inherit pkgs lib; };

  rwx = import ./pkgs/rwx.nix { inherit pkgs lib; };

  codeburn = import ./pkgs/codeburn.nix { inherit pkgs lib; };

  lockpicker = import ./pkgs/lockpicker.nix { inherit pkgs lib; };

  glab-tui = import ./pkgs/glab-tui.nix { inherit pkgs lib; };

  zeit = import ./pkgs/zeit.nix { inherit pkgs lib; };

  lanner = import ./pkgs/lanner.nix { inherit pkgs lib; };

  tokscale = import ./pkgs/tokscale.nix { inherit pkgs lib; };

  drydock = import ./pkgs/drydock.nix { inherit pkgs lib; };

  ghgrab = import ./pkgs/ghgrab.nix { inherit pkgs lib; };

  ai-jail = import ./pkgs/ai-jail.nix { inherit pkgs lib; };

  my-python-packages =
    ps: with ps; [
      pandas
      requests
      pip # The PyPA recommended tool for installing Python packages
      django
      pillow # The friendly PIL fork (Python Imaging Library)
      jupyter # A high-level dynamically-typed programming language
      notebook # Web-based notebook environment for interactive computing
    ];
  my-nodes-packages =
    ns: with ns; [
      prettier-plugin-toml
    ];
in
{
  nixpkgs.config = {
    allowUnfree = true;
    # libguestfs (pulled in by vagrant) is marked broken in current nixpkgs
    # unstable; allow evaluation until it is fixed upstream.
    problems.handlers = {
      libguestfs.broken = "warn";
      fabric.broken = "warn";
    };
  };

  home = {
    username = "papanito";
    homeDirectory = "/home/papanito";

    # TTY/login shells (rendered into ~/.profile).
    sessionVariables.SSH_AUTH_SOCK = sshAgentSocket;
  };

  # Graphical logins do not read ~/.profile: the GNOME/systemd user session takes
  # its environment from environment.d, which this option generates.
  systemd.user.sessionVariables.SSH_AUTH_SOCK = sshAgentSocket;

  programs = {
    # Let Home Manager install and manage itself.
    home-manager.enable = true;
    #ssh.startAgent = true;
    direnv = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
      nix-direnv.enable = true;
    };
  };

  # Check the Home Manager manual for the recommended version for your Nixpkgs.
  home.stateVersion = "26.05"; # Example, align with your nixpkgs release

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  home.packages = with pkgs; [
    # flakes
    inputs.pi-nix.packages."x86_64-linux".default
    inputs.omp-nix.packages."x86_64-linux".default
    inputs.herdr.packages."x86_64-linux".default
    #inputs.gwl.packages."x86_64-linux".default
    (pkgs.python3.withPackages my-python-packages)

    mise # package management for go an rustup
    pkg-config
    openssl

    ## nix tools
    nix-direnv # A fast, persistent use_nix implementation for direnv
    nixd # Nix LSP
    pyright # Python LSP
    terraform-ls # Terraform LSP
    colmena
    statix
    dconf2nix
    libsecret

    ## AI
    # AI coding agents from llm-agents.nix live in modules/llm-agents.nix
    ollama
    fabric-ai # Fabric: reusable AI prompt patterns for scripts, logs and commands
    (llm.withPlugins {
      llm-openrouter = true;
      llm-ollama = true;
    }) # simonw/llm CLI with OpenRouter and local Ollama providers
    llmfit
    codeburn # token/cost dashboard for AI coding sessions — vendored, see let block
    tokscale # CLI/TUI token usage and cost tracker for AI coding agents — vendored, see let block
    (lib.lowPrio llama-cpp) # C/C++ inference engine for LLaMA and other LLMs (CPU-only). lowPrio: handy also ships libggml-base.so.0

    ## Security
    keyguard-latest # Bitwarden alternative — official prebuilt 3.15.0 (nixpkgs keyguard lags behind, see let-block)
    opensnitch-ui
    betterleaks
    gitleaks # Scan git repos (or files) for secrets
    rbw # Alternative bitwarden cli
    shellcheck # Shell script analysis tool
    snyk # snyk library and cli utility
    tirith # URL security analysis for shell environments
    trivy

    ## Database
    dbeaver-bin # Universal SQL Client for developers, DBA and analysts. Supports MySQL, PostgreSQL, MariaDB, SQLite, and more
    dbgate # Database manager for MySQL, PostgreSQL, SQL Server, MongoDB, SQLite and others

    ## misc
    pueue
    neovim
    czkawka # Simple, fast and easy to use app to remove unnecessary files from your computer

    ## Build & Dev tools
    act # Run your GitHub Actions locally
    actionlint # Static checker for GitHub Actions workflow files
    bump # CLI tool to draft a GitHub Release for the next semantic version
    buildah # A tool which facilitates building OCI images
    buildkit # Concurrent, cache-efficient, and Dockerfile-agnostic builder toolkit
    buildkit-nix # Nix frontend for x
    buildkite-cli # A command line interface for Buildkite
    bun
    forgejo-cli
    #cargo
    go-task # Task runner / simpler Make alternative written in Go
    gh # github cli
    drydock # Live TUI dashboard for a fleet of git repos — vendored, see let block
    ghgrab # Browse/download files from GitHub, GitLab, Codeberg, Gitea, Forgejo — vendored, see let block
    ai-jail # bubblewrap sandbox for AI coding agents — vendored, see let block
    glab # gitlab cli
    glab-tui # TUI for GitLab/GitHub — vendored, see let block
    git-interactive-rebase-tool
    jid # json editor
    jless # json editor
    just # build tool
    zeit # command-line time tracker — vendored, see let block
    lazygit # Simple terminal UI for git commands
    lazyworktree
    rwx # TUI permissions/ownership manager — vendored build, see let block
    pre-commit
    worktrunk
    rustc
    rustup # Rust toolchain installer
    skaffold
    uv # Extremely fast Python package installer and resolver, written in Rust

    ### Linter and Formatter
    commitlint
    prettier # Code formatter
    prettier-plugin-go-template # Fixes prettier formatting for go templates
    vacuum-go # World's fastest OpenAPI & Swagger linter

    ### API
    bruno # Open-source IDE For exploring and testing APIs
    hurl # Command line tool that performs HTTP requests defined in a simple plain text format.
    insomnia # The most intuitive cross-platform REST API Client
    posting

    ### network
    aria2 # Lightweight, multi-protocol, multi-source, command-line download utility
    proton-vpn
    varia # Simple download manager based on aria2 and libadwaita

    ### Virtualization
    nemu # Ncurses UI for QEMU

    ### Storage
    goofys # A high-performance, POSIX-ish Amazon S3 file system written in Go
    gocryptfs # Encrypted overlay filesystem written in Go
    cryptor # Simple gocryptfs GUI
    steghide # Open source steganography program
    tomb # File encryption on GNU/Linux

    ## Terminal
    pay-respects
    gpg-tui # Terminal user interface for GnuPG
    timg # Terminal image and video viewer
    ticker # Terminal stock ticker with live updates and position tracking
    w3m # A text-mode web browser
    vhs # Tool for generating terminal GIFs with code
    yazi # terminal file explorer
    tuios # terminal multiplexer

    ### System tools
    erdtree # File-tree visualizer and disk usage analyzer
    lazyjournal

    ## Docker and Kubernetes
    dive # Tool for exploring each layer in a docker image
    popeye # Kubernetes cluster resource sanitizer

    ### IaC
    ansible
    ansible-lint
    terraform
    #terragrunt # A thin wrapper for Terraform that supports locking for Terraform state and enforces best practices
    terraform-docs # A utility to generate documentation from Terraform modules in various output formats
    tflint
    packer
    vagrant

    ### Cloud
    # azure-cli removed 2026-11-03: unbuildable since nixpkgs upgraded invoke to
    # 3.x while its dep fabric still requires invoke <3.0. Re-enable once fixed upstream.
    google-cloud-sdk
    google-compute-engine # Google Compute Engine tools and services
    hcloud # A command-line interface for Hetzner Cloud, a provider for cloud virtual private servers1
    ibmcloud-cli # Command line client for IBM Cloud
    python312Packages.hcloud # Library for the Hetzner Cloud API
    (lib.lowPrio wrangler) # Command-line interface for all things Cloudflare Workers.
    # lowPrio, not plain wrangler: 26.05's wrangler and pi-coding-agent both
    # vendor lib/node_modules/@types/node/index.d.ts, which buildEnv treats as a
    # hard collision. Priorities make the shell's copy win; the .d.ts files are
    # compile-time only, so dropping wrangler's copy changes nothing at runtime.
    cloudflare-cli # CLI for interacting with Cloudflare
    cloudflare-utils # Helpful Cloudflare utility program

    ## fun
    genact # Nonsense activity generator
    nms # A command line tool that recreates the famous data decryption effect seen in the 1992 movie Sneakers

    ## GNOME Stuff
    guake # Drop-down terminal on F12 (replaces the removed ddterm extension; dconf lives in private_modules/gnome.nix)
    flameshot
    wike # Wikipedia Reader for the GNOME Desktop
    mousam # Weather app with current, hourly and daily forecasts
    vte # Provides vte.2,91.typelib
    libhandy # Provides Handy-1.typelib
    gjs # JavaScript bindings for GNOME
    gtk-layer-shell # Library to create panels and other desktop components for Wayland using the Layer Shell protocol
    gnome-network-displays # miracast implementation for GNOME
    gnomeExtensions.keep-awake # Keep your computer awake! Prevents that your computer activates sceensaver, turns off screen(s) or goes to hibernate when not actively used for a while.
    gnomeExtensions.gsconnect
    gnomeExtensions.top-bar-organizer
    gnomeExtensions.tray-icons-reloaded # Maintained successor of topiconsfix/topicons-plus, which were removed from nixpkgs GNOME extension set
    #gnomeExtensions.campeek # Removed from nixpkgs extension set: upstream only supports GNOME 48, nixpkgs ships GNOME 49/50/51 (was CamPeek@gamalsherif1.github.io)
    # Failing on current shell (pointerWatcher.js import error), stays disabled — keep for nixpkgs updates, do not add to enabled-extensions
    gnomeExtensions.paperwm
    gnomeExtensions.status-area-horizontal-spacing # Reduce the horizontal spacing between icons in the top-right status area
    gnomeExtensions.veil
    gnomeExtensions.just-perfection # Tweak Tool to Customize GNOME Shell, Change the Behavior and Disable UI Elements
    # Failing on current shell (boxLayout.set_vertical TypeError), stays disabled — keep for nixpkgs updates, do not add to enabled-extensions
    gnomeExtensions.display-configuration-switcher # Quickly change the display configuration from the system menu.
    lockpicker # GNOME front-end for hashcat password recovery — vendored, see let block
    lanner # GTK4/libadwaita token usage and cost dashboard for AI coding agents — vendored, see let block
    #gnomeExtensions.another-window-session-manager # Close open windows gracefully and save them as a session.
    #gnomeExtensions.sermon # SerMon: an extension for monitoring and managing systemd services, cron jobs, docker and podman containers
    #gnomeExtensions.window-state-manager # Automatically remember and restore window state and positions.
    wtype # xdotool type for wayland

    ### Comm
    element-desktop # A feature-rich client for Matrix.org
    irssi
    signal-desktop

    ### Browser, Mail, ...
    deluge
    mutt
    profile-sync-daemon
    evince
    vivaldi # browser
    poppler-utils # PDF
    nextcloud-client
    speechd # Common interface to speech synthesis
    morphosis # Convert your documents

    ## Media
    pinta
    gimp
    zint-qt # barcode creatoe
    glabels-qt

    ## Google
    #gam # Command line management for Google Workspace
    gws # One CLI for all of Google Workspace
  ];

  # services.postgresql = {
  #   enable = true;
  #   package = pkgs.postgresql_17;
  #   enableTCPIP = true;
  #   # port = 5432;
  #   authentication = pkgs.lib.mkOverride 10 ''
  #     #...
  #     #type database DBuser origin-address auth-method
  #     local all       all     trust
  #     # ipv4
  #     host  all      all     127.0.0.1/32   trust
  #     # ipv6
  #     host all       all     ::1/128        trust
  #   '';
  # };
}
