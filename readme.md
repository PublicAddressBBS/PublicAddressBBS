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
| `release/` | Destination for the expanded, fork-preserving Redux distribution |
| `environment/` | Environment component inventory and setup packaging plan |
| `running-your-bbs.md` | The operator's guide |

## Downloads

The Redux v1.1 release is being prepared. The download plan is:

- **BBS release:** `publicAddress-redux-v1.1.sit`, for installation in an existing Mac OS 9 guest.
- **Separate environment release:** a prepared QEMU image, with its matching launcher and setup files.

Neither release artifact has been published yet. The QEMU image will be a
release attachment, not a file committed under `environment/`. The expanded
BBS tree and portable environment installers will be added as they are prepared
and tested. See the [environment inventory](environment/readme.md) for their status.

## Working on the Code

Clone [PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source)
for the Pascal modules, compiler tools and tests. Its
[build guide](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md)
describes the shared build/deploy commands. This distribution repository does
not carry a second copy of the development tree.
