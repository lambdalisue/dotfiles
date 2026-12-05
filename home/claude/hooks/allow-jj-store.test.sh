#!/bin/bash
# Table test for allow-jj-store.sh: each case feeds the hook an event and
# checks the stores it leaves in sandbox.filesystem.allowWrite.
#
#   bash home/claude/hooks/allow-jj-store.test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
hook="$here/allow-jj-store.sh"
fail=0

tmp="$(mktemp -d "${TMPDIR:-/tmp}/allow-jj-store.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
tmp="$(cd "$tmp" && pwd -P)"

repo="$tmp/repo"
ws="$repo/.claude/worktrees/feature"
mkdir -p "$repo/.jj/repo" "$ws/.jj" "$ws/src/deep" "$tmp/plain"
printf '../../../../.jj/repo' >"$ws/.jj/repo"
store="$repo/.jj/repo"

settings="$tmp/settings.json"

check() {
    local name="$1" before="$2" event="$3" want="$4" got
    printf '%s' "$before" >"$settings"
    printf '%s' "$event" | CLAUDE_SETTINGS_FILE="$settings" "$hook" >/dev/null 2>&1
    got="$(jq -c '.sandbox.filesystem.allowWrite // []' "$settings")"
    if [[ "$got" != "$want" ]]; then
        printf 'FAIL %s\n  want=%s\n  got =%s\n' "$name" "$want" "$got"
        fail=1
    fi
}

base='{"model":"opus","sandbox":{"filesystem":{"allowWrite":["/a"]}}}'

check "session in a workspace allows its repository's store" \
    "$base" "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$ws\"}" \
    "[\"/a\",\"$store\"]"

check "session below a workspace's root allows the store" \
    "$base" "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$ws/src/deep\"}" \
    "[\"/a\",\"$store\"]"

check "an absent allowWrite is created" \
    '{"model":"opus"}' "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$ws\"}" \
    "[\"$store\"]"

check "a store already allowed is not added twice" \
    "{\"sandbox\":{\"filesystem\":{\"allowWrite\":[\"$store\"]}}}" \
    "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$ws\"}" \
    "[\"$store\"]"

check "the main checkout needs nothing beyond ." \
    "$base" "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$repo\"}" \
    '["/a"]'

check "a directory outside jj is left alone" \
    "$base" "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$tmp/plain\"}" \
    '["/a"]'

check "entering a workspace by relative path allows its store" \
    "$base" "{\"hook_event_name\":\"PostToolUse\",\"tool_name\":\"EnterWorktree\",\"cwd\":\"$repo\",\"tool_input\":{\"path\":\".claude/worktrees/feature\"}}" \
    "[\"/a\",\"$store\"]"

printf '%s' "$base" >"$settings"
printf '{"hook_event_name":"SessionStart","cwd":"%s"}' "$ws" |
    CLAUDE_SETTINGS_FILE="$settings" "$hook" >/dev/null 2>&1
if [[ "$(jq -r .model "$settings")" != "opus" ]]; then
    printf 'FAIL other settings survive\n'
    fail=1
fi

if [[ "$fail" == 0 ]]; then
    echo "ok"
fi
exit "$fail"
