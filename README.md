<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
    <img alt="xpra-apps: your server's apps, as windows on your laptop" src="docs/assets/banner-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/opasch/xpra-apps/actions/workflows/lint.yml"><img alt="lint status" src="https://github.com/opasch/xpra-apps/actions/workflows/lint.yml/badge.svg"></a>
  <a href="https://github.com/opasch/xpra-apps/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/opasch/xpra-apps/total?color=1f7a5c"></a>
  <a href="https://github.com/opasch/xpra-apps/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/opasch/xpra-apps?color=1f7a5c"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-1f7a5c"></a>
  <a href="CODE_OF_CONDUCT.md"><img alt="Contributor Covenant 2.1" src="https://img.shields.io/badge/Contributor%20Covenant-2.1-1f7a5c"></a>
  <img alt="Clients: Linux, ChromeOS, macOS" src="https://img.shields.io/badge/clients-Linux%20%7C%20ChromeOS%20%7C%20macOS-1f7a5c">
  <img alt="Written in bash" src="https://img.shields.io/badge/written%20in-bash-1f7a5c">
</p>

# xpra-apps

Open GUI apps that run on your Linux server as ordinary windows on your laptop,
whether it's a Chromebook, a Mac, or another Linux machine. It's one command over SSH.

<p align="center">
  <img alt="Terminal: xpra-apps list shows the server's apps; xpra-apps open chrome opens its window; detach keeps it running" src="docs/assets/demo.svg" width="760">
</p>

The app keeps running on the server when you close the window or the laptop
sleeps. The next `open` puts it back on screen, from the same laptop or a
different one. Terminal tools can run in a tmux session the same way.

xpra-apps is a thin wrapper around [xpra](https://xpra.org/), which does all
the real work of forwarding windows. What xpra-apps adds:

- **One line per app** in a config file on the server, instead of a script per app
- **Starts the app only when needed** and reuses a session that's already running
- **No duplicate windows**: `open` does nothing if the app is already on screen
- **Survives closing the terminal** you launched it from
- **Fails clearly**: SSH timeouts, a check that the window actually opened, and log tails when it didn't
- **Linux, ChromeOS and macOS clients** from the same script

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/how-it-works-dark.svg">
  <img alt="1. The client asks xpra-apps-server over SSH to start chrome. 2. The server replies with its display number. 3. The client attaches to that xpra session over SSH, and chrome's window appears on the laptop." src="docs/assets/how-it-works-light.svg" width="100%">
</picture>

`xpra-apps-server` reads `~/.config/xpra-apps/apps.conf` on the server and
starts each app in its own xpra session (or tmux session). The client asks the
server to start an app, then attaches the xpra client to that session.

## Requirements

| Where  | What |
|--------|------|
| Server | Linux, [xpra](https://github.com/Xpra-org/xpra/wiki/Download), an SSH server; `tmux` for terminal apps |
| Client | `ssh`, `bash`, [xpra](https://github.com/Xpra-org/xpra/wiki/Download). On macOS, install the `Xpra.app` build from xpra.org (Apple Silicon is supported). |

Use a recent xpra (5 or later) and, if you can, similar versions on both
ends. Distribution packages are often old; xpra.org has its own repositories.

**The apps themselves aren't included.** Install whatever you want to run
(browsers, editors, desktop apps) on the server as usual, under their own
licenses.

## Install

Get the code on both machines, either with git (easy to update with `git pull`):

```sh
git clone https://github.com/opasch/xpra-apps.git
cd xpra-apps
```

or by downloading the latest release:

```sh
curl -fsSL https://github.com/opasch/xpra-apps/releases/latest/download/xpra-apps.tar.gz | tar -xz
cd xpra-apps-*
```

### 1. Server

```sh
./install.sh server
```

This installs `~/.local/bin/xpra-apps-server` and creates
`~/.config/xpra-apps/apps.conf` from the example. Edit it:

```
# NAME      DISPLAY  COMMAND
chrome      100      exec google-chrome --user-data-dir="$HOME/.config/chrome-xpra" --no-first-run
xterm       101      exec xterm
codex-cli   tmux     cd ~/projects/myproject && exec codex
```

- `DISPLAY` is an xpra display number unique to each app, or `tmux` for a terminal app.
- `COMMAND` runs in a bash login shell, so `~/.local/bin` and anything in `~/.profile` is on its `PATH`.
- Run `xpra-apps-server check` to validate the file.

### 2. SSH from the client to the server

Set up key-based login and a host alias, so that `ssh myserver` works
without a password. In the client's `~/.ssh/config`:

```
Host myserver
    HostName server.example.com
    User me
    IdentityFile ~/.ssh/id_ed25519
```

Use a separate key for each client device, so you can revoke one without
touching the others. On macOS, add `UseKeychain yes` and `AddKeysToAgent yes`
to keep the key's passphrase in the Keychain.

### 3. Client

```sh
./install.sh client
```

Then set `REMOTE_HOST=myserver` in `~/.config/xpra-apps/config`.

## Usage

```sh
xpra-apps list              # the server's apps: running or not, attached here or not
xpra-apps open chrome       # start if needed, then show the window here
xpra-apps open -f chrome    # replace a window that's already attached
xpra-apps detach chrome     # close the window; chrome keeps running on the server
xpra-apps close chrome      # close the window and stop chrome on the server
xpra-apps log chrome        # client log, for troubleshooting
xpra-apps open codex-cli    # tmux apps attach in the current terminal (detach: Ctrl-b d)
```

To keep the short command names you're used to, add aliases:

```sh
alias remote-chrome='xpra-apps open chrome'
```

## Configuration

**Client** (`~/.config/xpra-apps/config`; see [examples/config.example](examples/config.example)):

| Setting | Default | Purpose |
|---------|---------|---------|
| `REMOTE_HOST` | none | SSH host (alias) of the server. Required. |
| `REMOTE_CMD` | `~/.local/bin/xpra-apps-server` | Server helper path |
| `SSH_OPTS` | `-o ConnectTimeout=10 -o ServerAliveInterval=30 -o ServerAliveCountMax=3` | Options for the client's SSH calls |
| `XPRA` | auto-detected | Path to the xpra client |
| `XPRA_ATTACH_OPTS` | `--ssh=ssh --opengl=no --notifications=no --audio=no --system-tray=no` | Options for `xpra attach` |
| `XPRA_ENV` | none | Environment for the xpra client, e.g. `GDK_BACKEND=x11` |

**Server** (`~/.config/xpra-apps/server.conf`, optional):

| Setting | Default | Purpose |
|---------|---------|---------|
| `XPRA_START_OPTS` | `--daemon=yes --exit-with-children=yes --terminate-children=yes --notifications=no --pulseaudio=no --mdns=no` | Options for `xpra start` |
| `START_TIMEOUT` | `20` | Seconds to wait for a new session to come up |
| `STOP_GRACE` | `5` | Seconds `close` gives the app to quit cleanly before ending the session |
| `STOP_TIMEOUT` | `30` | Seconds `open` waits for leftovers of a previous run before killing them |

The xpra session ends when its app exits, and `close` also stops the app.

### Desktop (Electron) apps

Apps such as Claude Desktop, ChatGPT and VS Code work well, with two things
worth knowing:

- Pass `--ozone-platform=x11 --disable-gpu`, since xpra sessions have no GPU:
  ```
  claude   104   exec claude-desktop --ozone-platform=x11 --disable-gpu
  ```
- They allow one instance at a time, and their helper processes can take
  15 seconds or more to exit. `open` waits for a previous run's leftovers before
  starting a new one, and reports it clearly if the app quits because it's
  already running somewhere else on the server.

## Platform notes

**ChromeOS (Crostini).** Install xpra inside the Linux container. Set
`XPRA_ENV='GDK_BACKEND=x11'` if windows misbehave. If you reach your server
through a VPN or mesh network (Tailscale, NordVPN Meshnet, …), check that the
server's name resolves *inside* the container: `ssh myserver` must work from
the Linux terminal, not just from ChromeOS.

**macOS.** See the [Mac setup checklist](docs/macos.md) for step-by-step
instructions. The client works with the bash 3.2 that macOS ships. Put
`~/.local/bin` on your `PATH` in `~/.zprofile`. `--ssh=ssh` (in the default
`XPRA_ATTACH_OPTS`) makes xpra use OpenSSH, so it follows your
`~/.ssh/config`.

## Troubleshooting

- `could not reach` / `could not start`: run `ssh myserver true`. xpra-apps uses exactly the same SSH setup.
- `the xpra client exited`: the last lines of the log are printed; `xpra-apps log NAME` shows more.
- A session fails to start on the server: its log is printed, and kept in `~/.cache/xpra-apps-server/NAME.xpra.log` there.
- `quit right after starting`: the app ended as soon as it started, typically because another copy of it is already running on the server.
- `xpra-apps-server: command not found` errors: set `REMOTE_CMD` to the full path.

## Development

```sh
tests/smoke.sh   # needs xpra, Xvfb and xterm; runs client and server on this machine
```

The smoke test uses a fake `ssh` that runs commands locally, so it needs no
server, but it does open (and close) a real xterm window.

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Alternatives

If you want a whole remote desktop rather than single windows, look at
[X2Go](https://wiki.x2go.org/) or xpra's own desktop mode. On Wayland-to-Wayland
setups, [waypipe](https://gitlab.freedesktop.org/mstoeckl/waypipe) is another option.

## Changes

See the [changelog](CHANGELOG.md) for what's new in each release.

## License

[MIT](LICENSE). xpra is a separate project under its own license (GPL-2.0-or-later)
and isn't included here.
