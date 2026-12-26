# CLAUDE.md

Personal dotfiles managed with Nix flakes: **nix-darwin** for the macOS system
layer, and **home-manager**, standalone on every OS, for the user environment
(macOS on Apple Silicon, and Linux). The repository is public.

## Commands

```bash
just switch   # activate everything on this machine: home-manager, then nix-darwin (needs root)
just home     # activate home-manager only, no root
just build    # build without activating
just update   # update desktop app release tags and all flake inputs
```

`just` picks the home-manager target from the host architecture. The nix-darwin
role is `default`, or `private` for the attmcojp cachix (needs
`~/.config/nix/netrc`): `just role=private switch`. On Linux the distro owns the
system, so only the home-manager step runs.

## Where a change goes

| Change | File |
| --- | --- |
| Dotfile | Under `home/`, linked from `nix/home/files.nix` with `link "${dotfilesDir}/home/…"` |
| CLI tool | `nix/home/packages.nix` |
| GUI app (cask) or macOS-only formula | `nix/darwin/homebrew.nix` |
| The user's own desktop apps on Linux | `nix/home/desktop-apps.nix` (Homebrew casks on macOS) |
| macOS defaults (Dock, Finder, keyboard) | `nix/darwin/system.nix` |
| Claude Code `settings.json` | `nix/home/claude-settings.nix` |
| Claude Code and Codex wiring, Codex settings | `nix/home/coding-agents.nix` |
| Global Claude Code instructions, rules, hooks, agents | `home/claude/` |
| Skills shared by Claude Code and Codex | `home/agents/skills/` |

Links point into this checkout, so editing a linked file takes effect at once.
Run `just home` only when the set of links, packages or settings changes; a new
file must be tracked by Git first, because a flake sees only tracked files.
