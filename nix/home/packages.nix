{
  config,
  lib,
  pkgs,
  isDarwin,
  mmdr,
  akasha,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  akasha-cortex = akasha.akasha-cortex.packages.${system}.default;
  archive = akasha.akasha-archive.packages.${system}.default;
  # On macOS the documents live in iCloud Drive, which carries them between
  # machines. A wrapper says so rather than a session variable, because a
  # GUI-launched agent never sees the shell's. A caller that names its own
  # archive or data directory (a trial, a test) keeps it.
  akasha-archive =
    if isDarwin then
      pkgs.writeShellScriptBin "akasha-archive" ''
        if [ -z "''${AKASHA_ARCHIVE:-}" ] && [ -z "''${AKASHA_DATA:-}" ]; then
          export AKASHA_ARCHIVE=${lib.escapeShellArg "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs/Akasha/Archive"}
        fi
        exec ${lib.getExe archive} "$@"
      ''
    else
      archive;
in
{
  # git, git-lfs, jujutsu: managed in git.nix
  # cacert: deliberately absent — the Nix installer already puts nss-cacert in
  #   ~/.nix-profile, and home-manager-path installs into that same profile, so
  #   adding it here makes the profile build fail on a conflicting
  #   etc/ssl/certs/ca-bundle.crt. The shells fall back to the profile's own
  #   bundle instead (see fish conf.d/00-env.fish).
  # gh: managed in gh.nix via programs.gh
  # direnv, fzf: managed in shell.nix via programs.* modules
  home.packages = with pkgs; [
    akasha-archive
    akasha-cortex
    _1password-cli  # the `op` command; the desktop app is installed by hand
    awscli2  # the `aws` command
    bash
    cachix  # pushes to / authenticates against the caches wired up in nix/darwin
    deno  # required by denops.vim
    ffmpeg
    fish
    ghq
    gnupg
    grpcurl
    just
    mise
    # neovim: from Homebrew (nix/darwin/homebrew.nix, nix/home/linuxbrew.nix),
    #   which ships new releases well before nixpkgs-unstable does.
    nodejs  # required by copilot.vim
    ripgrep
    sccache
    tmux
    uv
    # The plain `vim` is built without Lua, which vim-lese needs; LuaJIT keeps
    # its matchers as fast as on Neovim.
    (vim-full.override {
      guiSupport = false;
      lua5_5 = luajit;
    })
    wget
    # code outline viewer; the `zat` rule in home/claude/rules/tools tells agents to reach for it first.
    # Checks are skipped: zat 0.5.3's tests/outline_test.rs aborts with heap
    # corruption ("corrupted size vs. prev_size", SIGABRT) on x86_64-linux,
    # though the binary itself builds fine.
    (zat.overrideAttrs { doCheck = false; })
    zsh

    # Renderers the fish cd-style fzf widgets preview directories with: glow
    # for a Markdown README, bat for any other README, eza for the tree shown
    # when there is none.
    bat
    eza
    glow

    # Renderers the figures Claude Code plugin draws diagrams with; a block
    # whose renderer is missing stays as plain code.
    d2
    graphviz  # `dot`
    mmdr  # mermaid; from the mermaid-rs-renderer flake input
    resvg  # rasterizes SVG for dot/d2/svg/math and high-density mermaid

    # Language servers Neovim's built-in LSP client starts (see
    # home/config/nvim/plugin.d/lsp.lua). Deno's own server comes with `deno`.
    bash-language-server
    gopls
    lua-language-server
    protols
    pyright
    ruff
    rust-analyzer
    shellcheck  # bash-language-server lints through it
    tailwindcss-language-server
    terraform-ls
    typescript-language-server
    vim-language-server
    vscode-langservers-extracted  # eslint and json
    yaml-language-server
  ];
}
