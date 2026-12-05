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
      "Bash(~/.agents/skills/ai-memory/notebook.ts:*)"
      "EnterWorktree"
    ];
    defaultMode = "auto";
  };
  sandbox = {
    enabled = true;
    # It talks to the user's own machine over the tailnet, which the sandbox's
    # proxy refuses, and writes ~/notebook.
    excludedCommands = [
      "~/.agents/skills/ai-memory/notebook.ts *"
      # vitro starts and drives VMs through its own lock and state under
      # ~/.local/state/vitro; the commands it runs stay isolated in the guest.
      "vitro *"
    ];
    filesystem.allowWrite = [
      # nix evaluates flakes through a SQLite cache under ~/.cache/nix; read-only
      # there, every `nix develop` fails with "attempt to write a readonly
      # database".
      "${homeDirectory}/.cache/nix"
      # notes.ts creates notes in the notebook.
      "${homeDirectory}/notebook"
      # pnpm takes its store operation lock under ~/Library/pnpm/store.
      "${homeDirectory}/Library/pnpm"
      "${homeDirectory}/.cache/gh"
      "${homeDirectory}/.cache/cclens"
    ]
    # A session opened in a jj workspace (.claude/worktrees/<name>) has only
    # that workspace as ".", but every jj command takes
    # <repo>/.jj/repo/git_import_export.lock. allowWrite accepts neither globs
    # nor cwd-relative paths, so each repository is named.
    ++ map (repo: "${homeDirectory}/ghq/github.com/${repo}/.jj/repo") [
      "adroit-app/Adroit"
      "adroit-app/adroit-client-core"
      "adroit-app/adroit-desktop-client"
      "arto-app/Arto"
      "arto-app/arto-app.github.io"
      "arto-app/arto-markdown"
      "arto-app/arto-web"
      "arto-app/homebrew-tap"
      "calendrop-app/Calendrop"
      "calendrop-app/calendrop-brand"
      "felis-terminal/felis"
      "fixpoint/knowtus"
      "kanaemi-app/kanaemi"
      "kanaemi-app/kanaemi-app.github.io"
      "kanaemi-app/kanaemi-dict"
      "kanaemi-app/vim-kanaemi"
      "lambdalisue/cattery"
      "lambdalisue/cclens"
      "lambdalisue/domainslate"
      "lambdalisue/dotfiles"
      "lambdalisue/famulen"
      "lambdalisue/kuchiyose"
      "lambdalisue/nix-github-release"
      "lambdalisue/nvim-aibo"
      "lambdalisue/rs-metrics-process"
      "lambdalisue/vim-guise"
      "lambdalisue/vim-jin"
      "lambdalisue/vim-lese"
      "lambdalisue/vitro"
      "lambdalisue/zenn-articles"
      "probitas-test/claude-plugins"
      "probitas-test/echo-servers"
      "probitas-test/probitas"
      "probitas-test/probitas-packages"
      "probitas-test/probitas-test.github.io"
      "probitas-test/trap-servers"
      "unofficial-national-economy/service"
      "vim-fall/fall.vim"
    ];
    # A multi-user install builds through the daemon, so nix needs its socket.
    network.allowUnixSockets = [ "/nix/var/nix/daemon-socket/socket" ];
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
    ];
    # Go binaries such as gh verify TLS through com.apple.trustd.agent; without
    # it they fail with "x509: OSStatus -26276" even when the host is allowed.
    enableWeakerNetworkIsolation = true;
  };
  hooks = {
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
  };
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
