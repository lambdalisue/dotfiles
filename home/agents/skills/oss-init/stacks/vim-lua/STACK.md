# Vim / Neovim plugin in Lua

Read with `SKILL.md` when the project is a Vim/Neovim plugin written in Lua
that runs on both Neovim and Vim built with `+lua`. Copy `templates/` here
over the common templates. A Neovim-only plugin does not use this stack.

## Placeholders

Besides the common ones:

| Placeholder | Value |
| --- | --- |
| `{{module}}` | the Lua module name: the repository name without a `vim-` prefix or a `.vim` / `.nvim` suffix (`vim-furui` → `furui`) |

It names `lua/{{module}}/`, `plugin/{{module}}.vim`, `doc/{{module}}.txt` and
the `g:loaded_{{module}}` guard.

## Look up

Every tool comes from nixpkgs through `flake.lock`; there is nothing to pin
by hand. The Windows CI job takes Neovim, StyLua, selene and
lua-language-server from their latest releases.

## Rules

- **Both hosts, one Lua.** Code is written in the Lua 5.1 subset that
  LuaJIT (Neovim, some Vim builds) and every PUC Lua Vim links (5.1–5.5)
  share. `stylua.toml` sets `syntax = "Lua51"`, so `goto`, `//` and bitwise
  operators fail `just fmt-check`; `vim.yml` builds on selene's `lua51`, so
  library calls added after 5.1 (`table.unpack`, `utf8`) fail `just lint`.
- **Host differences live in `lua/{{module}}/host.lua` only.** `vim.yml`
  declares only the part of `vim` that both hosts provide (`vim.fn`, `vim.g`,
  `vim.b`, `vim.w`, `vim.t`, `vim.v`). Anything else — `vim.api`, `vim.cmd`,
  `vim.uv`, `vim.command`, `vim.list` — fails selene everywhere but in
  `host.lua`, which opts out with `--# selene: allow(incorrect_standard_library_use)`.
  Grow `host.lua` with what the plugin needs; the template holds `call` and
  `cmd`. Differences verified on Vim 9.2 (Lua 5.5.1 and LuaJIT):
  - `vim.fn` cannot take a plain Lua table on Vim (`cannot convert value`);
    `host.call` converts arguments to `vim.list` / `vim.dict`.
  - Vim returns lists and dicts as userdata; `host.call` returns plain tables.
  - Ex commands are `vim.command` on Vim and `vim.cmd` on Neovim.
  - Vim's `require` searches `lua/` in `'runtimepath'` as Neovim does; no
    loader is needed.
- **Every test runs on every host.** `test/run.lua` runs each
  `test/**/*_test.lua` inside the host that loaded it; `just test` runs it on
  Neovim, Vim with PUC Lua and Vim with LuaJIT (the devShell builds both
  Vims). `just test <filter>` narrows by test name, `just test-on <host>`
  narrows by host. The runner is the project's own because busted, mini.test
  and vusted run only on Neovim or outside any host. A host-free test is not
  split out: the hosts start in milliseconds.
- **Types are checked.** Public functions carry LuaCATS annotations, and
  `just lint` fails on any lua-language-server warning (`.luarc.json`).
- **The tag is the release, and nothing more.** Plugin managers install from
  Git at a tag, where nothing can stamp a file, so the source holds no
  version. Publishing a GitHub Release with notes written by hand is the
  whole release: no release workflow, no assets, no Nix package — so neither
  `VERSION` nor nix-github-release applies. A dependent plugin detects
  features (`pcall(require, ...)`, a field's presence), not versions.
- **Windows runs Neovim only.** Vim's Windows builds load Lua from a DLL the
  CI job does not provide; the job sets `HOSTS=nvim` and runs the same
  `just ci`.
- **`doc/{{module}}.txt` is the user manual.** Commands, mappings, options
  and highlights users configure are documented there; `docs/spec/` keeps
  the behaviour and the formats extension authors rely on.

## Layout

| Path | What lives there |
| --- | --- |
| `plugin/{{module}}.vim` | load guard, commands and `<Plug>` mappings; thin Vim script that calls into Lua |
| `autoload/{{module}}.vim` | the Vim script API, when users call the plugin from Vim script |
| `lua/{{module}}/` | the implementation; `host.lua` holds every host difference |
| `test/` | `run.lua` and `*_test.lua` |
| `doc/` | the Vim help file |

Scopes for `AGENTS.md`: `plugin`, `lua` (or one per submodule of
`lua/{{module}}/` once it has several), `test`, `doc`.
