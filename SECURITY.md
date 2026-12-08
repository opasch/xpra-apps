# Security policy

## Supported versions

Security fixes go into the latest release only.

| Version | Supported |
|---------|-----------|
| 0.1.x   | Yes       |

## Reporting a vulnerability

Please **don't open a public issue** for security problems. Report them
privately through GitHub's
[private reporting form](https://github.com/opasch/xpra-apps/security/advisories/new)
(the **Security** tab, then **Report a vulnerability**). Only the maintainer
can see reports made there.

Please include:

- What the problem is and what an attacker could do with it
- Steps to reproduce, or a minimal example
- The xpra-apps version, and your client and server OS

This is a small project maintained in spare time. I'll acknowledge reports
as soon as I can, keep you updated while working on a fix, and credit you in
the release notes unless you'd rather not be named.

## Scope

In scope: the code in this repository, which is the client (`bin/xpra-apps`),
the server helper (`server/xpra-apps-server`) and `install.sh`. For example:
command injection through app names or replies from the server, unsafe file
permissions, or files written where other users can tamper with them.

Out of scope, so please report these upstream:

- **xpra** itself: see the [xpra project](https://github.com/Xpra-org/xpra/security)
- **OpenSSH**, **tmux**, or the apps you run through xpra-apps

## How xpra-apps handles security

- All traffic goes over **SSH**, using your existing keys and
  `~/.ssh/config`. xpra-apps opens no network ports of its own, and the xpra
  sessions it starts listen only on local sockets on the server.
- **`apps.conf` is code.** Each line's command runs as your user on the
  server, so only you should be able to write to that file.
- **App names are validated** on both ends (letters, digits, `_`, `.` and `-`
  only) before they're used in remote commands.
- The launcher scripts generated on the server
  (`~/.cache/xpra-apps-server/*.sh`) are readable and executable by your user
  only.
