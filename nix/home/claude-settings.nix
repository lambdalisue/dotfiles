# Only intentional preferences belong here; application-owned values stay local.
{ homeDirectory }:
{
  model = "opus";
  effortLevel = "high";
  permissions = {
    allow = [
      "Bash(jj describe:*)"
      "Bash(jj new:*)"
      "Bash(jj split:*)"
      "Bash(jj squash:*)"
      "Bash(jj absorb:*)"
      "Bash(jj rebase:*)"
      "Bash(jj edit:*)"
      "Bash(jj restore:*)"
      "Bash(jj undo:*)"
      "Bash(jj git init:*)"
      "Bash(jj git fetch:*)"
      "Bash(jj workspace add:*)"
      "Bash(akasha-cortex:*)"
      "Bash(akasha-archive:*)"
      "EnterWorktree"
    ];
    defaultMode = "auto";
  };
  sandbox = {
    enabled = true;
    excludedCommands = [
      # vitro starts and drives VMs through its own lock and state under
      # ~/.local/state/vitro; the commands it runs stay isolated in the guest.
      # Only a call that is this command alone matches; enforce-vitro.sh
      # refuses a VM start wrapped in anything else.
      "vitro *"
    ];
    # Write access covers where routine work lands, not just the session's
    # cwd: a refusal there only teaches the agent to retry unsandboxed, which
    # protects nothing. Work spans sibling clones (a crate taken by path from
    # ../<repo>), and a jj workspace keeps its store in the main checkout.
    # allowWrite takes no globs, so ~/ghq is named whole.
    filesystem.allowWrite = [
      "${homeDirectory}/ghq"
      # nix's flake eval cache, gh, uv, pnpm, codex runtimes, cclens.
      "${homeDirectory}/.cache"
      # cargo's index cache and git checkouts; ~/.cargo/bin stays read-only.
      "${homeDirectory}/.cargo/registry"
      "${homeDirectory}/.cargo/git"
      "${homeDirectory}/.npm"
      # pnpm takes its store operation lock under ~/Library/pnpm/store.
      "${homeDirectory}/Library/pnpm"
      # codex writes sessions and logs here; the codex review skills run it.
      "${homeDirectory}/.codex"
      # Akasha Cortex and Archive: their databases, and the folder that iCloud
      # carries between machines (the documents and what each machine changed).
      "${homeDirectory}/.local/share/akasha"
      "${homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs/Akasha"
      # vitro's lock, VM records and overlays, its regenerated ssh_config, and
      # golden images. excludedCommands only matches a command line that starts
      # with `vitro`, so vitro called from a just recipe or a script runs here.
      # This covers the qemu backend only: lume (the macOS backend) still fails
      # to create files under ~/.lume even with that directory allowed.
      "${homeDirectory}/.local/state/vitro"
      "${homeDirectory}/.local/share/vitro"
      "${homeDirectory}/.config/vitro"
    ];
    # ~/ghq includes this repository, so the source of this policy is kept out
    # of a sandboxed command's reach; edit it with the Edit tool instead.
    filesystem.denyWrite = [
      "${homeDirectory}/ghq/github.com/lambdalisue/dotfiles/nix/home/claude-settings.nix"
    ];
    # A multi-user install builds through the daemon, so nix needs its socket.
    network.allowUnixSockets = [
      "/nix/var/nix/daemon-socket/socket"
      # qemu's QMP socket, which vitro drives each VM through.
      "${homeDirectory}/.local/state/vitro/vms"
    ];
    # vitro probes for a free loopback port to forward the guest's SSH to.
    network.allowLocalBinding = true;
    network.allowedDomains = [
      # Skill `!` context lines run sandboxed before the model can pass
      # allowed_domains, and /pr-review and /pr-update call gh there.
      "api.github.com"
      # git clone / jj git fetch over HTTPS.
      "github.com"
      "codeload.github.com"
      "objects.githubusercontent.com"
      # `gh run view --log` downloads job logs from these.
      "results-receiver.actions.githubusercontent.com"
      "productionresultssa*.blob.core.windows.net"
      # The flake registry that `nix shell nixpkgs#…` resolves through.
      "channels.nixos.org"
      # Flakes that pin nixpkgs to a channel release's nixexprs tarball.
      "releases.nixos.org"
      # codex signed in with ChatGPT calls its model API here; the codex
      # review skills run it sandboxed.
      "chatgpt.com"
    ];
    # Go binaries such as gh verify TLS through com.apple.trustd.agent; without
    # it they fail with "x509: OSStatus -26276" even when the host is allowed.
    enableWeakerNetworkIsolation = true;
  };
  hooks = {
    SessionStart = [
      {
        hooks = [
          {
            type = "command";
            command = "~/.claude/hooks/load-pinned-memories.sh";
            timeout = 10;
          }
        ];
      }
    ];
    PreToolUse = [
      {
        matcher = "Write";
        hooks = [
          {
            type = "command";
            command = "~/.claude/hooks/warn-mod-rs.sh";
            timeout = 5;
          }
        ];
      }
      {
        matcher = "Bash";
        hooks = [
          {
            type = "command";
            command = "~/.claude/hooks/enforce-perl.sh";
            timeout = 5;
          }
          {
            type = "command";
            command = "~/.claude/hooks/enforce-jj.sh";
            timeout = 5;
          }
          {
            type = "command";
            command = "~/.claude/hooks/enforce-nix-path.sh";
            timeout = 5;
          }
          {
            type = "command";
            command = "~/.claude/hooks/enforce-vitro.sh";
            timeout = 5;
          }
        ];
      }
      {
        matcher = "Task|Agent";
        hooks = [
          {
            type = "command";
            command = "~/.claude/hooks/enforce-subagent-model.sh";
            timeout = 5;
          }
        ];
      }
    ];
    PostToolUse = [
      {
        matcher = "Bash";
        hooks = [
          {
            type = "command";
            command = "~/.claude/hooks/remind-enter-worktree.sh";
            timeout = 5;
          }
        ];
      }
    ];
  };
  statusLine = {
    type = "command";
    command = "bun x ccusage statusline";
    padding = 0;
  };
  enabledPlugins = {
    "gh-as@gh-as" = true;
    "rust-analyzer-lsp@claude-plugins-official" = true;
    "frontend-design@claude-plugins-official" = true;
    "lua-lsp@claude-plugins-official" = true;
    "probitas@probitas-test" = true;
    "swift-lsp@claude-plugins-official" = true;
    "cclens@cclens" = true;
    "kuchiyose@kuchiyose" = true;
    "figures@figures" = true;
    "vitro@vitro" = true;
    "akasha-cortex@akasha-cortex" = true;
    "akasha-archive@akasha-archive" = true;
    # Plugins enabled on the claude.ai account load here too. These stay on
    # there; in the terminal they went unused while every session paid for
    # their skill descriptions and the servers they try to connect to.
    "cowork-plugin-management@synced" = false;
    "data@synced" = false;
    "design@synced" = false;
    "engineering@synced" = false;
    "pdf-viewer@synced" = false;
    "productivity@synced" = false;
  };
  extraKnownMarketplaces = {
    gh-as = {
      source = {
        source = "github";
        repo = "lambdalisue/gh-as";
      };
      autoUpdate = true;
    };
    probitas-test = {
      source = {
        source = "github";
        repo = "probitas-test/claude-plugins";
      };
    };
    cclens = {
      source = {
        source = "github";
        repo = "lambdalisue/cclens";
      };
      autoUpdate = true;
    };
    kuchiyose = {
      source = {
        source = "github";
        repo = "lambdalisue/kuchiyose";
      };
    };
    figures = {
      source = {
        source = "github";
        repo = "natsukium/claude-code-figures-plugin";
      };
    };
    vitro = {
      source = {
        source = "github";
        repo = "lambdalisue/vitro";
      };
      autoUpdate = true;
    };
    akasha-cortex = {
      source = {
        source = "github";
        repo = "akasha-app/akasha-cortex";
      };
      autoUpdate = true;
    };
    akasha-archive = {
      source = {
        source = "github";
        repo = "akasha-app/akasha-archive";
      };
      autoUpdate = true;
    };
  };
  # A connector stays available on claude.ai when it is denied here.
  deniedMcpServers = [
    { serverName = "claude.ai Sentry"; }
  ];
  pluginConfigs = {
    "agents-md@builtin" = {
      options = {
        instructionFiles = "claude-md-or-agents-md";
      };
    };
  };
  remoteControlAtStartup = true;
  agentPushNotifEnabled = true;
  inputNeededNotifEnabled = true;
  autoCompactEnabled = true;
  editorMode = "normal";
  theme = "auto";
  tui = "default";
  verbose = false;
  skipAutoPermissionPrompt = true;
  skipWorkflowUsageWarning = true;
}
