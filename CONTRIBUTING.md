# Contributing to xpra-apps

Thanks for your interest! Bug reports, fixes, and notes on platforms or apps
that do or don't work are all welcome.

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By taking part, you agree to uphold it.

## Reporting a bug

[Open an issue](https://github.com/opasch/xpra-apps/issues) and include:

- What you ran, what you expected, and what happened, with the full output
- `xpra-apps log NAME` from the client
- `~/.cache/xpra-apps-server/NAME.xpra.log` from the server, if the app didn't start
- Your client OS (Linux distribution, ChromeOS, or macOS version and chip)
- `xpra --version` on both ends
- The app's line from `apps.conf`

Remove hostnames, usernames and anything else private before posting.

Reports from macOS are especially useful, since that's the least tested client.

To report a security problem, follow the [security policy](SECURITY.md) instead of opening a public issue.

## Scope

xpra-apps is deliberately a thin wrapper: xpra does the real work, and the
project stays a few small shell scripts with no dependencies beyond xpra, SSH
and (for terminal apps) tmux. Changes that keep it that way are the easiest to
accept. For something bigger, please open an issue to discuss it first.

## Making changes

1. Fork the repo and create a branch.
2. Make your change, following the guidelines below.
3. Run the checks:
   ```sh
   shellcheck bin/xpra-apps server/xpra-apps-server install.sh tests/smoke.sh
   tests/smoke.sh
   ```
   The smoke test runs the client and server on one machine, using a fake
   `ssh` that runs commands locally. It needs `xpra`, `Xvfb` and `xterm`, and
   briefly opens a real xterm window.
4. If you can, also test against a real server, especially for changes to
   starting and stopping apps.
5. Add a line under **Unreleased** in [CHANGELOG.md](CHANGELOG.md).
6. Open a pull request describing what changed and how you tested it.

CI runs shellcheck on every push and pull request.

## Guidelines

- **The client must work with bash 3.2**, the version macOS ships. In
  `bin/xpra-apps`, don't use arrays, associative arrays, `${var,,}`,
  `mapfile`/`readarray`, `|&` or `&>>`. The server script runs on Linux only
  and can use modern bash.
- **Keep shellcheck clean.** If a warning is intentional, disable it on that
  line with a comment saying why, as the existing code does.
- **Fail clearly.** Error messages should say what went wrong and what to try
  next, and never leave a hung process or a dead window behind.
- **Match the surrounding code**: four-space indentation, small functions, and
  comments that explain *why* rather than *what*.
- **Keep docs in step.** Update the README (and `docs/` if relevant) when you
  change commands, settings or behavior.

## License

By contributing, you agree that your contributions are licensed under the
project's [MIT License](LICENSE).
