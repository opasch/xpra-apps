# Setting up a Mac client

A step-by-step checklist for using xpra-apps from a Mac, including Apple
Silicon (M1–M4) models. It assumes the server side is already installed and
working (see the [README](../README.md#1-server)).

Replace these placeholders with your own values throughout:

| Placeholder | Meaning |
|---|---|
| `myserver` | The SSH alias you'll use for the server |
| `server.example.com` | The server's hostname or IP address |
| `me` | Your username on the server |

Run every command in the Mac's **Terminal** app.

## 1. Network

- [ ] Make sure the Mac can reach the server. If you normally connect through
  a VPN or mesh network (Tailscale, NordVPN Meshnet, WireGuard, …), install
  its macOS app and turn it on.
- [ ] Check that the server answers:
  ```sh
  ping -c 1 server.example.com
  ```

## 2. An SSH key for this Mac

- [ ] Create a key just for this Mac, so you can revoke it without touching
  your other devices. Set a passphrase when asked:
  ```sh
  ssh-keygen -t ed25519 -C "macbook"
  ```
- [ ] Authorize it on the server:
  ```sh
  ssh-copy-id -i ~/.ssh/id_ed25519.pub me@server.example.com
  ```
  If the server doesn't accept password logins, add the key from a device
  that already has access instead. On the Mac, run `cat ~/.ssh/id_ed25519.pub`
  and copy the line. Then on the other device run
  `ssh myserver 'cat >> ~/.ssh/authorized_keys'`, paste the line, press
  Enter, then Ctrl-D.
- [ ] Add the server to `~/.ssh/config` (`nano ~/.ssh/config`). The
  `UseKeychain` and `AddKeysToAgent` lines keep the key's passphrase in the
  macOS Keychain:
  ```
  Host *
      AddKeysToAgent yes
      UseKeychain yes
      IdentityFile ~/.ssh/id_ed25519

  Host myserver
      HostName server.example.com
      User me
      IdentitiesOnly yes
  ```
- [ ] Test it. This should print the server's hostname without asking for a
  password:
  ```sh
  ssh myserver hostname
  ```

## 3. xpra (only needed for windowed apps)

Terminal (`tmux`) apps need nothing beyond SSH, so you can skip this step if
that's all you use.

- [ ] Download the **macOS** build of xpra from [xpra.org](https://xpra.org/).
  On Apple Silicon, pick the **arm64** build. Prefer the same major version as
  the server's (`xpra --version` on the server).
- [ ] Drag **Xpra.app** to **Applications** and open it once. If macOS blocks
  it, go to **System Settings → Privacy & Security → Open Anyway**.
- [ ] Check that it runs:
  ```sh
  /Applications/Xpra.app/Contents/MacOS/Xpra --version
  ```

## 4. Install xpra-apps

- [ ] Get the code. With git, which macOS offers to install the first time
  you run it:
  ```sh
  git clone https://github.com/opasch/xpra-apps.git ~/xpra-apps
  ```
- [ ] Run the installer:
  ```sh
  cd ~/xpra-apps && ./install.sh client
  ```
- [ ] Add `~/.local/bin` to your `PATH`, then **open a new Terminal window**:
  ```sh
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zprofile
  ```
- [ ] Point the client at your server:
  ```sh
  printf 'REMOTE_HOST=myserver\n' > ~/.config/xpra-apps/config
  ```
- [ ] Optional: add short aliases to `~/.zshrc` for the apps you use most:
  ```sh
  echo "alias remote-browser='xpra-apps open chrome'" >> ~/.zshrc
  ```

## 5. Test

Use the app names from the server's `apps.conf`. `chrome` and `codex-cli`
below are examples.

- [ ] Run `xpra-apps list`. It should show the server's apps.
- [ ] If you have a tmux app: run `xpra-apps open codex-cli`. It should appear
  in this terminal. Detach with **Ctrl-b**, then **d**.
- [ ] Run `xpra-apps open chrome`. A window should appear.
- [ ] Run `xpra-apps list`. The app's row should say **running** and **attached**.
- [ ] Run `xpra-apps close chrome`, then `xpra-apps list`. It should say
  **stopped** and **no**.
- [ ] Check how it feels: whether text is sharp on a Retina screen, and
  whether Cmd+C / Cmd+V work in the remote window. xpra swaps Cmd and Ctrl by
  default on macOS.

If something fails, `xpra-apps log NAME` shows the client log, and the
README's [troubleshooting](../README.md#troubleshooting) section covers common
errors. Please [open an issue](https://github.com/opasch/xpra-apps/issues)
with the output if it looks like a bug.

## 6. Decide what stays remote

- [ ] Many desktop apps (browsers, Electron apps such as Claude Desktop,
  ChatGPT or VS Code) run natively on macOS and feel much better there than
  in a remote window. Keep remote only what needs the server's files,
  network, or long-running sessions.

**Only one device can show an app at a time.** xpra lets one client attach to
a session, so opening an app on the Mac takes its window away from any other
device. The app keeps running on the server.
