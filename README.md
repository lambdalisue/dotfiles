# dotfiles

[![nix](https://github.com/lambdalisue/dotfiles/actions/workflows/nix.yml/badge.svg)](https://github.com/lambdalisue/dotfiles/actions/workflows/nix.yml)

My personal dotfiles managed with [nix-darwin] and [home-manager].

The user environment ([home-manager]) is standalone and works on both macOS and
Linux; the macOS system layer ([nix-darwin]) is separate. On Linux the system is
owned by the distro (e.g. Fedora) and Nix contributes only the home-manager
generation — there is no system layer. `just switch` runs whatever applies to
the current machine.

[nix-darwin]: https://github.com/LnL7/nix-darwin
[home-manager]: https://github.com/nix-community/home-manager

## Initial setup

On a fresh machine, run `scripts/bootstrap.sh` — the same command on both
platforms. It detects the OS and runs what applies: on **macOS** the numbered
steps 01-08 (Homebrew, nix-darwin system layer, home-manager); on **Linux** just
Nix + home-manager (the distro owns the system, so the macOS-only steps are
skipped).

```console
$ ./scripts/bootstrap.sh
```

Each step does exactly one thing, is idempotent, and works standalone, so if a
step fails you can fix it and re-run `bootstrap.sh`, or run just the step you
need by hand. A failing step does not stop the run: the remaining steps still
execute, and `bootstrap.sh` lists everything that failed at the end and exits
non-zero — so read that summary rather than assuming a clean finish.

| Script                           | What it does                                        |
| -------------------------------- | --------------------------------------------------- |
| `scripts/bootstrap.sh`           | Fresh-machine setup (macOS: 01-08; Linux: Nix + home-manager) |
| `scripts/01-install-nix.sh`      | Install Nix (official multi-user installer) — both OS |
| `scripts/install-nix-single-user.sh` | Single-user (daemonless) Nix install for SELinux-enforcing Linux (Fedora); called by bootstrap in place of 01 |
| `scripts/02-install-homebrew.sh` | Install Homebrew (macOS)                            |
| `scripts/04-prepare-etc.sh`      | Move aside the `/etc` files nix-darwin wants to own (macOS) |
| `scripts/05-clean-backups.sh`    | Remove stale `*.before-home-manager` symlink backups — both OS |
| `scripts/06-activate.sh`         | macOS first activation: nix-darwin system + home-manager (`#default`, public caches) |
| `scripts/activate-home.sh`       | Activate home-manager only (public caches) — both OS; the shared home step |
| `scripts/set-login-shell.sh`     | Set fish as the login shell on Linux (nix-darwin does this on macOS) |
| `scripts/08-clear-zsh-cache.sh`  | Clear the stale zsh profile cache (macOS)          |

On macOS, running the steps by hand instead of `bootstrap.sh`:

```console
$ ./scripts/01-install-nix.sh
$ ./scripts/02-install-homebrew.sh
$ ./scripts/04-prepare-etc.sh
$ ./scripts/06-activate.sh          # public; for the private cache see below
$ ./scripts/08-clear-zsh-cache.sh
```

`bootstrap.sh` uses the default public-cache activation; for the private role
use `scripts/activate-private.sh` instead (see below).

Open a new terminal when activation finishes. The private binary cache is fully
opt-in — nothing on this default path touches it.

**Private activation (opt-in).** `scripts/06-activate.sh` uses the `#default`
role and the public caches only. To activate the `#private` role and its
private binary cache instead, run the separate `scripts/activate-private.sh`. It
needs credentials in `~/.config/nix/netrc` (never committed) and aborts without
them.

**If activation fails partway.** home-manager (run with `-b before-home-manager`)
backs up each pre-existing target it replaces to `<file>.before-home-manager` and
then refuses to run while that backup exists, so a half-finished activation
blocks every retry.
Run `scripts/05-clean-backups.sh` to clear it: it deletes only backups that are
themselves symlinks (they hold no data) and reports any real file or directory
for you to resolve by hand. Then re-run `scripts/06-activate.sh`.

### Before you run it

- Clone this repository to `~/ghq/github.com/lambdalisue/dotfiles` (e.g. with
  `ghq get lambdalisue/dotfiles`). `dotfilesDir` in `flake.nix` derives from
  that path by convention; clone elsewhere only if you also override
  `dotfilesDir` on the configuration.
- Configurations are selected by an explicit role name, not by hostname, so the
  command works on any machine regardless of its `LocalHostName`. Two roles are
  provided in `flake.nix`: `default` (generic, public caches) and `private`,
  which additionally enables a private binary cache.
- Migrating a machine off the Determinate installer? Remove it first:
  `sudo -i /nix/nix-installer uninstall`.

### Clean up Homebrew

After confirming all Nix-managed packages work, change `cleanup` in
`nix/darwin/homebrew.nix` from `"none"` to `"zap"`, then re-apply the system
layer:

```console
$ ./scripts/switch.sh          # or: just switch
```

## Usage

### Apply configuration

`just switch` activates whatever applies to the current machine — on macOS the
nix-darwin system layer (via `scripts/switch.sh`, which collapses Homebrew's
sudo prompts) plus home-manager; on Linux just home-manager. The home-manager
target is auto-selected from the host architecture:

```console
$ just switch
```

Override the nix-darwin role — `default` (public caches) or `private` (adds the
private binary cache, needs `~/.config/nix/netrc`):

```console
$ just role=private switch
```

The individual steps `just switch` wraps, if you want to run one directly:

```console
$ ./scripts/switch.sh                              # macOS system layer (role arg optional)
$ home-manager switch --flake .#aarch64-darwin     # user env on Apple Silicon macOS
$ home-manager switch --flake .#x86_64-linux       # user env on Fedora etc.
```

### Preview changes

Build without activating to check for errors:

```console
$ just build
```

### Update dependencies

Use the same commands on Linux and macOS to update dependencies and apps:

```console
$ just update
$ just switch
```

`just update` refreshes the Cattery, Arto, and Kanaemi release tags in
`flake.nix` from GitHub's latest published releases, then updates all flake
inputs (including nixpkgs, nix-darwin, and home-manager). It requires `deno`
and `gh`, both provided by this configuration; authenticate with `gh auth login`
if needed. Linux uses these release pins and their binary caches; on macOS,
`just switch` updates
the Homebrew casks. The installed versions can differ while a Homebrew tap
is catching up with a release.

On Linux, Kanaemi is registered with IBus. After the first `just switch`,
log out and back in, then add Kanaemi under Japanese in GNOME's input sources.

## Linux (Fedora etc.)

On Linux the distro owns the system, so there is no nix-darwin — only
home-manager runs. `scripts/bootstrap.sh` handles this: it installs Nix and
activates home-manager, skipping the macOS-only steps (Homebrew and `/etc`
preparation).

```console
$ ./scripts/bootstrap.sh
```

On Fedora and other **SELinux enforcing** hosts the multi-user nix-daemon
triggers SELinux denials (and the upstream installer aborts outright), so
`bootstrap.sh` automatically installs Nix **single-user (daemonless)** via
`scripts/install-nix-single-user.sh`. With no daemon and no daemon socket, that
whole class of SELinux problem disappears and SELinux stays enforcing —
untouched. (Determinate's installer is intentionally not used.)

`bootstrap.sh` also sets fish as the login shell (the Linux equivalent of what
nix-darwin does on macOS); log out and back in for it to take effect.

Afterwards `just switch` (home-only on Linux) handles day-to-day updates.
macOS-only entries (Homebrew, Arto, ssh) are excluded
automatically. The home-manager target is picked from the host architecture; to
run it directly instead of via `bootstrap.sh`/`just`:

```console
$ nix run github:nix-community/home-manager -- switch --flake .#x86_64-linux -b before-home-manager
```

## Uninstall

`scripts/uninstall.sh` performs a complete clean uninstall — it removes
nix-darwin, Nix (the `/nix` store volume, daemon, and `_nixbld` users), and
Homebrew, and restores the `/etc` backups made during setup, returning the
machine to a pre-bootstrap state. It is destructive and effectively
irreversible, so it prompts for confirmation first:

```console
$ ./scripts/uninstall.sh          # prompt before doing anything
$ ./scripts/uninstall.sh --yes    # skip the prompt (non-interactive)
```

Reboot afterwards to finish removing the `/nix` volume.

## Structure

```
flake.nix                    # Flake entry point (darwinConfigurations + homeConfigurations)
justfile                     # `just switch` / `build` / `update` helpers
scripts/                     # bootstrap.sh (both OS) + numbered macOS steps, install-nix-single-user.sh, activate-home.sh, set-login-shell.sh, activate-private.sh, switch.sh, uninstall.sh
nix/
  darwin/                    # macOS system layer (nix-darwin), imported only by darwinConfigurations
    default.nix              # Nix settings, users, substituters
    system.nix               # macOS system preferences (Dock, Finder, etc.)
    homebrew.nix             # Declarative Homebrew cask/formula management
  home/                      # User environment (home-manager), standalone on every OS
    default.nix              # home-manager entry point (Darwin-only pieces gated on isDarwin)
    packages.nix             # CLI packages managed by Nix
    files.nix                # Dotfile symlinks (xdg.configFile, home.file)
    shell.nix                # direnv, fzf
    git.nix                  # git, git-lfs
home/                        # Raw dotfiles (symlinked into ~ by home-manager)
```

## Adding dotfiles

Claude and Codex are managed in `nix/home/coding-agents.nix`, with Claude's
preferences in `nix/home/claude-settings.nix`. Both use `mutableSettings`: a
`just home` merges declared preferences into writable configuration files,
preserving application-owned values. Removing a declaration does not remove
the corresponding local value; delete it locally when resetting a preference.

Personal skills have one source of truth in `home/agents/skills/`. Home Manager
links each skill into both `~/.agents/skills/` (Codex) and `~/.claude/skills/`
(Claude); edits are immediately visible to both. Add a skill directory there,
then run `just home` to register it with both applications. Do not copy skills
between discovery directories. Application-bundled skills and downloaded plugins
remain owned by their applications.

Activation removes old personal copies and retired Git workflows from
`~/.agents/skills/` and `~/.codex/skills/`. Unrelated locally installed skills
remain in place. Restart existing Codex sessions after
the first activation so their skill catalogs reflect the new links.

Only instruction files, hooks, rules, and repository-owned skills are linked.
Authentication, sessions, downloaded plugins, and other runtime state live in
the real `~/.claude` and `~/.codex` directories. The first activation migrates
legacy state without copying it and leaves compatibility links for old absolute
paths. Codex keeps its workspace sandbox and uses automatic approval review.

1. Place the file under `home/` (e.g. `home/config/foo/` for `~/.config/foo/`)
2. Add a symlink entry in `nix/home/files.nix`:

   ```nix
   # For ~/.config/ files (link is config.lib.file.mkOutOfStoreSymlink)
   xdg.configFile."foo".source = link "${dotfilesDir}/home/config/foo";

   # For ~/ files
   home.file.".foo".source = link "${dotfilesDir}/home/foo";
   ```

3. Apply: `just switch` (dotfile symlinks are home-manager-managed)

## Akasha

What agents know about me lives outside this repository, in two commands Home
Manager installs, with their skills as plugins: [Akasha Cortex][] keeps short
memories, [Akasha Archive][] keeps whole documents. Nothing they hold belongs
here. Memories pinned in Cortex reach every Claude Code session through the
`load-pinned-memories.sh` hook; Codex reads them as `AGENTS.md` tells it to.

On macOS both travel between machines through `Akasha/` in iCloud Drive.
Archive uses it as it is. Cortex keeps its database on the machine, so connect
each new Mac once, after `just home`:

```console
$ akasha-cortex share "$HOME/Library/Mobile Documents/com~apple~CloudDocs/Akasha/Cortex"
$ akasha-cortex install model   # optional: semantic search
```

On Linux both stay on the machine, under `~/.local/share/akasha`.

Claude Code installs and updates the plugins by itself. Codex fetches them, and
later versions of them, when told to:

```console
$ codex plugin marketplace upgrade
```

[Akasha Cortex]: https://github.com/akasha-app/akasha-cortex
[Akasha Archive]: https://github.com/akasha-app/akasha-archive

## Private Git OAuth hosts

`git-credential-oauth` is installed with Git but is enabled only by local
configuration. Keep private hostnames in `~/.gitconfig.local`, which the shared
Git config already includes. For example (replace the example hostname):

```gitconfig
[credential "https://forge.example.com"]
  helper =
  helper = cache --timeout 7200
  helper = oauth-interactive
  oauthClientId = a4792ccc-144e-407e-86c9-5e7d8d9c3269
  oauthAuthURL = /login/oauth/authorize
  oauthTokenURL = /login/oauth/access_token
```

These OAuth values follow the [Forgejo documentation][forgejo-oauth]. The empty
helper resets inherited helpers only for this host; its tokens stay in memory
for two hours. The first authenticated Git operation opens a browser. The
`oauth-interactive` wrapper skips login when `GIT_TERMINAL_PROMPT=0`,
`GCM_INTERACTIVE=never`, or `credential.interactive=false` is set, so unattended
operations can use cached credentials and otherwise fail without opening a
browser. Other hosts keep their existing helpers.

[forgejo-oauth]: https://forgejo.org/docs/latest/user/authentication/oauth2-provider/

## Adding packages

- **CLI tools** — add to `home.packages` in `nix/home/packages.nix`
- **GUI apps (casks)** — add to `homebrew.casks` in `nix/darwin/homebrew.nix`
- **macOS-specific formulae** — add to `homebrew.brews` in `nix/darwin/homebrew.nix`

## License

<p xmlns:cc="http://creativecommons.org/ns#" xmlns:dct="http://purl.org/dc/terms/"><a property="dct:title" rel="cc:attributionURL" href="https://github.com/lambdalisue/dotfiles">dotfiles</a> by <a rel="cc:attributionURL dct:creator" property="cc:attributionName" href="https://github.com/lambdalisue">Alisue <lambdalisue@gmail.com></a> is marked with <a href="http://creativecommons.org/publicdomain/zero/1.0?ref=chooser-v1" target="_blank" rel="license noopener noreferrer" style="display:inline-block;">CC0 1.0<img style="height:22px!important;margin-left:3px;vertical-align:text-bottom;" src="https://mirrors.creativecommons.org/presskit/icons/cc.svg?ref=chooser-v1"><img style="height:22px!important;margin-left:3px;vertical-align:text-bottom;" src="https://mirrors.creativecommons.org/presskit/icons/zero.svg?ref=chooser-v1"></a></p>
