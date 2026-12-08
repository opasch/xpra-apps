#!/usr/bin/env bash
# Install xpra-apps for the current user.
#
#   ./install.sh client   on the laptop (Linux, ChromeOS or macOS)
#   ./install.sh server   on the Linux server that runs the apps

set -eu

here=$(cd "$(dirname "$0")" && pwd)
bin_dir=${BIN_DIR:-$HOME/.local/bin}
conf_dir=${XDG_CONFIG_HOME:-$HOME/.config}/xpra-apps

say() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

copy_example() {  # example-file target
    if [ -e "$2" ]; then
        say "kept existing $2"
    else
        cp "$here/examples/$1" "$2"
        say "created $2 (edit it)"
    fi
}

check_path() {
    case ":$PATH:" in
        *":$bin_dir:"*) ;;
        *)
            if [ "$(uname)" = Darwin ]; then rc=.zprofile; else rc=.profile; fi
            warn "$bin_dir is not on your PATH; add this line to ~/$rc:"
            say "    export PATH=\"$bin_dir:\$PATH\""
            ;;
    esac
}

install_client() {
    mkdir -p "$bin_dir" "$conf_dir"
    cp "$here/bin/xpra-apps" "$bin_dir/xpra-apps"
    chmod 755 "$bin_dir/xpra-apps"
    say "installed $bin_dir/xpra-apps"
    copy_example config.example "$conf_dir/config"

    if command -v xpra >/dev/null 2>&1 || [ -x /Applications/Xpra.app/Contents/MacOS/Xpra ]; then
        say "found xpra"
    elif [ "$(uname)" = Darwin ]; then
        warn "xpra not found; download the macOS build from https://xpra.org/ and move Xpra.app to /Applications"
    else
        warn "xpra not found; see https://github.com/Xpra-org/xpra/wiki/Download (Debian/Ubuntu: use xpra.org's repository for a current version)"
    fi
    command -v ssh >/dev/null 2>&1 || warn "ssh not found"
    check_path
}

install_server() {
    [ "$(uname)" = Linux ] || warn "the server side is meant for Linux"
    mkdir -p "$bin_dir" "$conf_dir"
    cp "$here/server/xpra-apps-server" "$bin_dir/xpra-apps-server"
    chmod 755 "$bin_dir/xpra-apps-server"
    say "installed $bin_dir/xpra-apps-server"
    copy_example apps.conf.example "$conf_dir/apps.conf"
    command -v xpra >/dev/null 2>&1 || warn "xpra not found; see https://github.com/Xpra-org/xpra/wiki/Download"
    command -v tmux >/dev/null 2>&1 || say "note: install tmux if you want terminal (tmux) apps"
}

case "${1:-}" in
    client) install_client ;;
    server) install_server ;;
    *) say "usage: $0 client|server"; exit 2 ;;
esac
