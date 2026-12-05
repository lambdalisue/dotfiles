#!/bin/bash
# Let the Bash sandbox write the jj store of the workspace a session works in.
#
# In a secondary jj workspace, .jj/repo is a file pointing at the main
# checkout's store, and every jj command writes there (the operation log and
# git_import_export.lock). The sandbox only allows "." — the workspace — and
# sandbox.filesystem.allowWrite takes neither globs nor cwd-relative paths, so
# the store is added to ~/.claude/settings.json here, which Claude Code reloads
# on change. Runs on SessionStart and after EnterWorktree.

set -euo pipefail

settings="${CLAUDE_SETTINGS_FILE:-$HOME/.claude/settings.json}"
command -v jq &>/dev/null || exit 0
[[ -f "$settings" ]] || exit 0

input=$(cat)
cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
entered=$(printf '%s' "$input" | jq -r '.tool_input.path // ""')

store_of() {
    local dir="$1"
    while [[ -n "$dir" && "$dir" != "/" ]]; do
        if [[ -f "$dir/.jj/repo" ]]; then
            (cd "$dir/.jj" && cd "$(cat repo)" && pwd -P) 2>/dev/null
            return
        fi
        [[ -d "$dir/.jj" ]] && return
        dir=$(dirname "$dir")
    done
}

stores=()
for dir in "$cwd" "$entered"; do
    [[ -n "$dir" ]] || continue
    [[ "$dir" == /* ]] || dir="$cwd/$dir"
    store=$(store_of "$dir")
    [[ -n "$store" ]] && stores+=("$store")
done
((${#stores[@]})) || exit 0

updated=$(jq --args '
    .sandbox.filesystem.allowWrite as $have
    | .sandbox.filesystem.allowWrite = reduce $ARGS.positional[] as $s
        ($have // []; if index([$s]) then . else . + [$s] end)
' "${stores[@]}" <"$settings")

if [[ "$updated" != "$(jq . "$settings")" ]]; then
    # Rewrite in place so the file keeps its inode and mode.
    printf '%s\n' "$updated" >"$settings"
fi
