#!/usr/bin/env bash
# Smoke test: runs the client and the server on this machine, with a fake
# `ssh` that executes commands locally. Needs xpra, Xvfb and xterm, and opens
# a real xterm window for a few seconds.

set -u

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
display=${TEST_DISPLAY:-177}
fails=0

cleanup() {
    "$root/server/xpra-apps-server" stop term >/dev/null 2>&1
    rm -rf "$tmp"
}
trap cleanup EXIT

export XDG_CONFIG_HOME=$tmp/conf XDG_CACHE_HOME=$tmp/cache
mkdir -p "$XDG_CONFIG_HOME/xpra-apps" "$tmp/bin"

cat >"$tmp/bin/ssh" <<'FAKE'
#!/usr/bin/env bash
# Fake ssh: drop options and the host, run the command locally.
while [ $# -gt 0 ]; do
    case "$1" in
        -[bcDEeFIiJLlmOopQRSWw]) shift 2 ;;
        -*) shift ;;
        *) shift; break ;;
    esac
done
exec bash -c "$*"
FAKE
chmod +x "$tmp/bin/ssh"
export PATH=$tmp/bin:$PATH

printf 'term %s exec xterm -T xpra-apps-smoke-test\n' "$display" >"$XDG_CONFIG_HOME/xpra-apps/apps.conf"
printf 'REMOTE_HOST=test.invalid\nREMOTE_CMD=%s\n' "$root/server/xpra-apps-server" \
    >"$XDG_CONFIG_HOME/xpra-apps/config"

client=$root/bin/xpra-apps
server=$root/server/xpra-apps-server

expect() {  # description, expected substring, command...
    local what=$1 want=$2 out
    shift 2
    out=$("$@" 2>&1)
    if printf '%s' "$out" | grep -q -- "$want"; then
        echo "ok   $what"
    else
        echo "FAIL $what: expected '$want', got:"; printf '%s\n' "$out" | sed 's/^/     /'
        fails=$((fails + 1))
    fi
}

expect "config check"            "looks good"        "$server" check
expect "rejects unsafe names"    "invalid app name"  "$client" open 'x;y'
expect "list before start"       "stopped"           "$client" list
expect "open"                    "term opened"       "$client" open term
expect "list after open"         "attached"          "$client" list
expect "open again is a no-op"   "already open"      "$client" open term
expect "detach"                  "still running"     "$client" detach term
sleep 1
expect "server keeps running"    "running"           "$server" list
expect "close"                   "stopped term"      "$client" close term
sleep 1
expect "list after close"        "stopped"           "$server" list

if [ "$fails" -gt 0 ]; then
    echo "$fails test(s) failed"
    exit 1
fi
echo "all tests passed"
