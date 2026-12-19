{
  config,
  lib,
  pkgs,
  dotfilesDir,
  isDarwin,
  desktopApps,
  akasha,
  ...
}:
let
  iCloudAkasha = "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs/Akasha";
  link = config.lib.file.mkOutOfStoreSymlink;
  # Flakes contain only tracked sources, so downloaded/synced skills are not
  # enrolled in Home Manager just because an application installed them.
  skills = lib.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../../home/agents/skills)
  );
  # The skills that ship with Akasha, from the same revision as its commands.
  akashaSkills = {
    akasha-cortex = "${akasha.akasha-cortex}/skills/akasha-cortex";
    akasha-cortex-dream = "${akasha.akasha-cortex}/skills/akasha-cortex-dream";
    akasha-archive = "${akasha.akasha-archive}/skills/akasha-archive";
  };
  claudeAssets = [
    "CLAUDE.md"
    "agents"
    "hooks"
    "rules"
  ];
  claudeManaged = claudeAssets ++ map (name: "skills/${name}") skills;
  codexAssets = [ "AGENTS.md" ];
  agents =
    map
      (agent: {
        source = "${dotfilesDir}/home/${agent.name}";
        target = "${config.home.homeDirectory}/.${agent.name}";
        managed = agent.assets;
      })
      [
        {
          name = "claude";
          assets = claudeManaged;
        }
        {
          name = "codex";
          assets = codexAssets;
        }
      ];
  migrationManifest = pkgs.writeText "coding-agent-directories.json" (builtins.toJSON agents);
  skillMigrationManifest = pkgs.writeText "coding-agent-skills.json" (
    builtins.toJSON {
      source = "${dotfilesDir}/home/agents/skills";
      roots = map (agent: "${config.home.homeDirectory}/.${agent}/skills") [ "agents" "codex" ];
      managed = skills;
      retired = [
        "ai-memory"
        "code-review"
        "deal-review"
        "git-commit"
        "git-commit-fixup"
        "git-commit-new"
        "git-commit-reword"
        "git-rebase"
        "git-resolve"
        "git-worktree"
        "pr-address"
      ];
    }
  );
  skillFiles =
    agent:
    lib.genAttrs (map (name: ".${agent}/skills/${name}") skills) (path: {
      source = link "${dotfilesDir}/home/agents/skills/${lib.last (lib.splitString "/" path)}";
      force = true;
    })
    // lib.mapAttrs' (name: source: lib.nameValuePair ".${agent}/skills/${name}" { inherit source; }) akashaSkills;
  assetFiles =
    agent: paths:
    lib.genAttrs (map (path: ".${agent}/${path}") paths) (path: {
      source = link "${dotfilesDir}/home/${agent}/${lib.removePrefix ".${agent}/" path}";
      # Legacy whole-directory links expose the source files during collision
      # checks. Migration separates the directories before linkGeneration.
      force = true;
    });
in
{
  programs.claude-code = {
    enable = true;
    package = if isDarwin then null else pkgs.claude-code;
    mutableSettings = true;
    settings = import ./claude-settings.nix { inherit (config.home) homeDirectory; };
    # Arto comes from Homebrew on macOS and from its flake elsewhere. It is
    # named by path because a GUI-launched Claude Code may not have Homebrew
    # or the home-manager profile on its PATH. `arto mcp`
    # opens only paths under its --allow directories; given any, it no longer
    # allows the directory it started in by default, so "." (resolved
    # against the session's directory) keeps the project allowed. Claude
    # Code's scratchpad lives under /tmp/claude-<uid>, and this account's uid
    # is 501 on macOS and 1000 on Linux. Paths are compared after links are
    # followed, hence /private/tmp on macOS.
    mcpServers.arto = {
      command =
        if isDarwin then
          "/opt/homebrew/bin/arto"
        else
          lib.getExe desktopApps.arto.packages.${pkgs.stdenv.hostPlatform.system}.default;
      args = [
        "mcp"
        "--allow"
        "."
      ]
      ++ lib.optionals isDarwin [
        "--allow"
        "${iCloudAkasha}/Archive"
      ]
      ++ [
        "--allow"
        "${config.home.homeDirectory}/Compost/AI-Notes"
        "--allow"
        (if isDarwin then "/private/tmp/claude-501" else "/tmp/claude-1000")
      ];
    };
  };

  programs.codex = {
    enable = true;
    mutableSettings = true;
    settings = {
      model = "gpt-6.1-sol";
      model_reasoning_effort = "medium";
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      sandbox_mode = "workspace-write";
      # Akasha Cortex and Archive write here from any project.
      sandbox_workspace_write.writable_roots = [
        "${config.home.homeDirectory}/.local/share/akasha"
      ]
      ++ lib.optionals isDarwin [ iCloudAkasha ];
      desktop.followUpQueueMode = "steer";
      features = {
        js_repl = false;
        memories = true;
        chronicle = true;
      };
      memories = {
        generate_memories = true;
        use_memories = true;
      };
      plugins =
        lib.genAttrs
          [
            "frontend-design@claude-plugins-official"
            "lua-lsp@claude-plugins-official"
            "rust-analyzer-lsp@claude-plugins-official"
            "probitas@probitas-test"
          ]
          (_: {
            enabled = true;
          });
      marketplaces = {
        claude-plugins-official = {
          source_type = "git";
          source = "https://github.com/anthropics/claude-plugins-official.git";
        };
        probitas-test = {
          source_type = "git";
          source = "https://github.com/probitas-test/claude-plugins.git";
        };
      };
    };
  };

  home.file =
    assetFiles "claude" claudeAssets
    // assetFiles "codex" codexAssets
    // skillFiles "claude"
    // skillFiles "agents";

  # Move state by rename, preserving open files and old absolute plugin paths.
  # The latter become compatibility links back to the real home directories.
  home.activation.migrateCodingAgentState =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
      ''
        run ${lib.getExe pkgs.python3} ${../../scripts/migrate-agent-state.py} ${migrationManifest} \
          ''${DRY_RUN_CMD:+--dry-run}
      '';

  home.activation.migrateCodingAgentSkills =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "migrateCodingAgentState" ]
      ''
        run ${lib.getExe pkgs.python3} ${../../scripts/migrate-agent-skills.py} ${skillMigrationManifest} \
          ''${DRY_RUN_CMD:+--dry-run}
      '';
}
