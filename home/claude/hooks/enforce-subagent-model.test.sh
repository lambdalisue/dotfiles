#!/bin/bash
# Table test for enforce-subagent-model.sh: each case is the model the hook
# should fill in ("" = leave the call alone) and the Agent call's input.
#
#   bash home/claude/hooks/enforce-subagent-model.test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
hook="$here/enforce-subagent-model.sh"
fail=0

check() {
    local want="$1" tool="$2" input="$3" out got
    out=$(jq -cn --arg tool "$tool" --argjson input "$input" \
        '{tool_name: $tool, tool_input: $input}' | "$hook")
    got=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.updatedInput.model // ""')
    if [[ "$got" != "$want" ]]; then
        printf 'FAIL want=[%s] got=[%s] :: %s\n' "$want" "$got" "$input"
        fail=1
    fi
    if [[ -n "$want" ]] && ! printf '%s' "$out" | jq -e --argjson input "$input" \
        '(.hookSpecificOutput.updatedInput | del(.model)) == $input' >/dev/null; then
        printf 'FAIL the rest of the input changed :: %s\n' "$input"
        fail=1
    fi
}

check "sonnet" Agent '{"subagent_type":"Explore","prompt":"find it"}'
check "opus" Agent '{"subagent_type":"Plan","prompt":"p"}'
check "opus" Agent '{"subagent_type":"general-purpose","prompt":"p"}'
check "opus" Agent '{"subagent_type":"claude","prompt":"p"}'
check "opus" Agent '{"prompt":"p"}'
check "sonnet" Task '{"subagent_type":"Explore","prompt":"find it"}'

check "" Agent '{"subagent_type":"Explore","model":"opus","prompt":"p"}'
check "" Agent '{"subagent_type":"general-purpose","model":"haiku","prompt":"p"}'
check "" Agent '{"subagent_type":"code-writer","prompt":"p"}'
check "" Agent '{"subagent_type":"fork","prompt":"p"}'
check "" Bash '{"command":"ls"}'

if [[ "$fail" == 0 ]]; then
    echo "ok"
fi
exit "$fail"
