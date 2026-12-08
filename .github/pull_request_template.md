## What does this change?

<!-- A short description of the change, and the issue it fixes if there is one (e.g. "Fixes #12"). -->

## How was it tested?

<!-- Which client OS, server and apps you tried, and what you ran. -->

## Checklist

- [ ] `shellcheck bin/xpra-apps server/xpra-apps-server install.sh tests/smoke.sh` is clean
- [ ] `tests/smoke.sh` passes
- [ ] Tested against a real server (if the change affects starting, stopping or attaching apps)
- [ ] The client (`bin/xpra-apps`) still works with bash 3.2: no arrays, `${var,,}`, `mapfile`, `|&` or `&>>`
- [ ] README and `docs/` updated, if commands, settings or behavior changed
- [ ] Line added under **Unreleased** in `CHANGELOG.md`

<!-- See CONTRIBUTING.md for details. -->
