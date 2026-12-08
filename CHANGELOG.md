# Changelog

All notable changes to xpra-apps are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- A changelog, and downloads, latest-release and code of conduct badges in the README.
- A download option in the install instructions, using the `xpra-apps.tar.gz`
  file now attached to each release.
- A release workflow that builds `xpra-apps.tar.gz` and attaches it to each
  published release, after checking that the tag matches the client's version.
- Contributing guidelines (`CONTRIBUTING.md`).
- Issue forms for bug reports, feature requests and setup reports, with
  links to the troubleshooting guide and the Mac setup checklist.
- A pull request template with a testing checklist.
- The Contributor Covenant 2.1 code of conduct, with reports sent through
  GitHub's private reporting form.
- A security policy (`SECURITY.md`): how to report vulnerabilities privately,
  with an acknowledgement within 7 days.

## [0.1.0] - 2026-12-08

First release.

### Added

- `xpra-apps` client with `list`, `open` (and `open -f`), `detach`, `close` and
  `log` commands, for Linux, ChromeOS (Crostini) and macOS. It's compatible with
  the bash 3.2 that macOS ships, and finds `Xpra.app` automatically.
- `xpra-apps-server` helper that runs each app from `apps.conf` in its own xpra
  session, or in a tmux session for terminal tools, and starts it only when it
  isn't already running.
- Status checks based on the xpra server process rather than `xpra list`, which
  can stall for 30 seconds or more on stale sessions.
- Clean handling of desktop (Electron) apps: `close` gives the app a few seconds
  to quit, and `open` waits for a previous instance to finish exiting.
- Clear failures: SSH timeouts, a check that the window really opened, and log
  tails from both ends when something goes wrong.
- `install.sh` for both sides, example configs, a smoke test, shellcheck CI, a
  GitHub Pages site and a Mac setup checklist.

[Unreleased]: https://github.com/opasch/xpra-apps/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/opasch/xpra-apps/releases/tag/v0.1.0
