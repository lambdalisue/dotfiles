#!/bin/bash
# Table test for enforce-vitro.sh: each case is the hook's expected exit code
# (0 = passes, 2 = blocked) and a Bash command as Claude would send it.
#
#   bash home/claude/hooks/enforce-vitro.test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
hook="$here/enforce-vitro.sh"
fail=0

check() {
    local want="$1" cmd="$2" got
    printf '%s' "$cmd" |
        jq -Rs --argjson off "${SANDBOX_OFF:-false}" \
            '{tool_name: "Bash", cwd: "/repo", tool_input: ({command: .} + if $off then {dangerouslyDisableSandbox: true} else {} end)}' |
        "$hook" >/dev/null 2>&1
    got=$?
    if [[ "$got" != "$want" ]]; then
        printf 'FAIL want=%s got=%s :: %s\n' "$want" "$got" "$cmd"
        fail=1
    fi
}

# --- a bare vitro call is taken out of the sandbox ---------------------------
check 0 "vitro run --rm linux -- getent hosts deb.debian.org"
check 0 "vitro run --rm --sync . linux -- sh -c 'apt-get update && apt-get install -y git'"
check 0 "vitro test"
check 0 "vitro build linux"

# --- anything around it keeps it sandboxed -----------------------------------
check 2 "vitro run --rm linux -- getent hosts deb.debian.org 2>&1 | tail -5"
check 2 "vitro run --rm linux -- getent hosts deb.debian.org > \$TMPDIR/out.txt"
check 2 "cd /repo && vitro run --rm --sync . linux -- just ci"
check 2 "vitro destroy linux-1 >/dev/null 2>&1; vitro run --rm linux -- true"
check 2 "vitro run linux 2>&1 | tail -3; vitro exec linux uname -a"
check 2 "timeout 600 vitro test"
check 2 "vitro restart linux-1 && vitro exec linux-1 true"
check 2 $'# prepare\ncd /repo && vitro run linux -- true'
check 2 $'vitro status # look first\nvitro run linux -- true'

# --- the sandbox is already off ----------------------------------------------
SANDBOX_OFF=true check 0 "cd /repo && vitro run --rm --sync . linux -- just ci 2>&1 | tail -20"

# --- calls that start no VM --------------------------------------------------
check 0 "vitro status --json 2>&1 | head -60"
check 0 "vitro exec linux-1 sh -c 'uname -a' | tail -3"
check 0 "vitro destroy linux-1 >/dev/null 2>&1"
check 0 "echo vitro run linux | wc -l"
check 0 "rg -n 'vitro run' README.md"
check 0 "jj log # then vitro run linux | tail"

if [[ "$fail" == 0 ]]; then
    echo "ok"
fi
exit "$fail"
