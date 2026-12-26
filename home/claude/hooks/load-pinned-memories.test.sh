#!/bin/bash
# Test for load-pinned-memories.sh against a stand-in akasha-cortex.
#
#   bash home/claude/hooks/load-pinned-memories.test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
hook="$here/load-pinned-memories.sh"
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
bin="$home/homebrew/bin"
mkdir -p "$bin"
jq_dir=$(dirname "$(command -v jq)")
fail=0

# The stand-in answers only the request for pinned memories.
cortex() {
    printf '%s' "$1" >"$home/answer"
    cat >"$bin/akasha-cortex" <<STUB
#!/bin/bash
[[ "\$1" == inspect ]] && jq -e '.pinned == true' >/dev/null || exit 9
cat "$home/answer"
exit $2
STUB
    chmod +x "$bin/akasha-cortex"
}

check() {
    local name="$1" want="$2" out
    # Only the stand-in's Homebrew prefix may supply akasha-cortex.
    out=$(echo '{}' | env -i HOME="$home" USER=nobody HOMEBREW_PREFIX="$home/homebrew" \
        PATH="/usr/bin:/bin:$jq_stub" "$hook")
    local status=$?
    if [[ $status != 0 ]] || { [[ -n "$want" ]] && [[ "$out" != *"$want"* ]]; } ||
        { [[ -z "$want" ]] && [[ -n "$out" ]]; }; then
        printf 'FAIL %s: status=%s want=[%s] got=[%s]\n' "$name" "$status" "$want" "$out"
        fail=1
    fi
}

# jq may live in a directory that also holds the real akasha-cortex.
jq_stub="$home/jq"
mkdir -p "$jq_stub"
ln -s "$jq_dir/jq" "$jq_stub/jq"

check "not installed" "could not be loaded: akasha-cortex is not installed"

cortex '{"version":3,"next":null,"items":[{"id":"tea","text":"Serve tea at four."},{"id":"hat","text":"Hats off indoors."}]}' 0
check "first pin" "- Serve tea at four. {id: tea}"
check "second pin" "- Hats off indoors. {id: hat}"

cortex '{"version":0,"next":null,"items":[]}' 0
check "no pins" ""

cortex '{"error":{"code":"unavailable","message":"the store is locked"}}' 1
check "failure" "the store is locked"

cortex 'not json' 0
check "broken answer" "could not be loaded: unexpected answer"

if [[ "$fail" == 0 ]]; then
    echo "ok"
fi
exit "$fail"
