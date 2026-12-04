# Public Address BBS

Public Address Redux brings the classic Mac BBS back to work. This repository
holds the distribution layout, environment setup and instructions for running
your own board. Pascal development lives in
[PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source).

Start with [Running Your BBS](running-your-bbs.md). It walks through installation,
separate Prod and Dev boards, Telnet access, automatic startup, VNC and module
deployment.

## What's Here

| Path | Contents |
|------|----------|
| `release/` | Expanded Redux distribution with resource forks and a verification manifest |
| `environment/` | Portable Windows launcher, service and watchdog setup |
| `running-your-bbs.md` | The operator's guide |

## Downloads

- **[Public Address Redux v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1):** `publicAddress-redux-v1.1.sit`, for installation in an existing Mac OS 9 guest.
- **[QEMU environment v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1):** `publicAddress-qemu-v1.1.zip`, a clean prepared disk with matching launch and service scripts.

Both downloads include SHA-256 checksums. The QEMU disk is a release attachment;
it is not committed to Git. Keep the downloaded template untouched and run a
working copy. The [environment instructions](environment/readme.md) cover local
paths, VNC credentials and automatic startup.

## Working on the Code

Clone [PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source)
for the Pascal modules, compiler tools and tests. Its
[build guide](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md)
describes the shared build/deploy commands. This distribution repository does
not carry a second copy of the development tree.
