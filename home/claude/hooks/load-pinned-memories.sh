#!/bin/bash
# SessionStart hook: put the memories pinned in Akasha Cortex in front of the
# agent. They are the rules that hold in every session, so a failure is said
# aloud: a session that silently lacks them looks like one that has none.

set -uo pipefail

# A GUI-launched Claude Code does not have Homebrew on PATH.
if [[ "$(uname)" == Darwin ]]; then
    default_prefix=/opt/homebrew
else
    default_prefix=/home/linuxbrew/.linuxbrew
fi
PATH="$PATH:${HOMEBREW_PREFIX:-$default_prefix}/bin"

fail() {
    echo "The pinned memories in Akasha Cortex could not be loaded: $1"
    echo "Tell the user, and read them with the akasha-cortex skill before acting."
    exit 0
}

command -v akasha-cortex >/dev/null || fail "akasha-cortex is not installed"
command -v jq >/dev/null || fail "jq is not installed"

answer=$(echo '{"pinned":true,"fields":["id","text"],"limit":1000}' | akasha-cortex inspect 2>&1) ||
    fail "$answer"
rules=$(jq -r '.items[] | "- \(.text) {id: \(.id)}"' <<<"$answer" 2>&1) ||
    fail "unexpected answer: $rules"

[[ -n "$rules" ]] || exit 0
echo "Standing rules the user has set, pinned in Akasha Cortex. Follow them in every task."
echo
echo "$rules"
