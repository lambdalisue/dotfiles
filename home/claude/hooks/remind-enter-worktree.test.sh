#!/bin/bash
# Table test for remind-enter-worktree.sh: each case is the workspace path the
# hook should tell the agent to enter ("" = no reminder) and a Bash command as
# Claude would send it, run from /repo.
#
#   bash home/claude/hooks/remind-enter-worktree.test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
hook="$here/remind-enter-worktree.sh"
fail=0

check() {
    local want="$1" cmd="$2" out got
    out=$(printf '%s' "$cmd" |
        jq -Rs '{tool_name: "Bash", cwd: "/repo", tool_input: {command: ., dangerouslyDisableSandbox: true}}' |
        "$hook")
    got=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.additionalContext // ""' |
        perl -ne 'print "$1\n" while /EnterWorktree \(path: "([^"]*)"\)/g')
    if [[ "$got" != "$want" ]]; then
        printf 'FAIL want=[%s] got=[%s] :: %s\n' "$want" "$got" "$cmd"
        fail=1
    fi
}

check "/repo/.claude/worktrees/x" "jj workspace add --name x -r 'trunk()' .claude/worktrees/x"
check "/repo/.claude/worktrees/x" "jj workspace add .claude/worktrees/x --name x -m 'feat: y'"
check "/abs/.claude/worktrees/x" "jj workspace add --name x /abs/.claude/worktrees/x"
check "/other/.claude/worktrees/x" "cd /other && jj workspace add --name x -r 'trunk()' .claude/worktrees/x && /bin/cp -c -R target .claude/worktrees/x/target"
check "/repo/.claude/worktrees/x" "jj --color never workspace add --name x .claude/worktrees/x"
check "/repo/.claude/worktrees/a" "jj workspace add --name a .claude/worktrees/a # comment .claude/worktrees/b"

check "/repo/.claude/worktrees/x" $'# make it\njj workspace add --name x .claude/worktrees/x'

check "" "jj workspace list"
check "" "jj workspace remove x"
check "" "jj describe -m 'workspace add'"
check "" "jj log -r 'workspace add'"
check "" "echo jj workspace add x"

if [[ "$fail" == 0 ]]; then
    echo "ok"
fi
exit "$fail"
