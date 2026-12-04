# Public Address BBS

Public Address Redux brings the classic Mac BBS back to Mac OS 9. A fresh
board is ready for someone to call in, pick a handle, and leave the first
message. If that someone is you, it's a good chance to see the stock menus
and welcome screen before you start making the board your own.

## What's Here

| Path | Contents |
|------|----------|
| [`release/`](release/readme.md) | A copy of the BBS files to browse |
| [`environment/`](environment/readme.md) | Windows setup for running the Mac, with VNC and optional automatic recovery |
| [`running-your-bbs.md`](running-your-bbs.md) | From the first boot to the first call and your first module change |

## Downloads

- Already have Mac OS 9? Open the StuffIt archive on the Mac. [Public Address Redux v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1)
- Starting on Windows? Get the prepared Mac disk with Prod and Dev ready to run. [QEMU Environment v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1)

Both downloads include SHA-256 checksums. Give the QEMU disk a spare copy
before you start. The guide takes you through the first call on either setup.
[Running Your BBS](running-your-bbs.md)

## Working on the Code

The companion repository has the Pascal modules and Windows build tools.
If you've ever wished a menu told new callers a little more, you can try a
change on Dev and call in to see how it reads on a terminal before you put
it on Prod. [PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source)
