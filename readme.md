# Public Address BBS

Fire up Mac OS 9, open Public Address, and make the first call to your own
board. Once you've got a handle and a main menu, give the place a name and
put something in the welcome screen worth calling back for.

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

Want to teach the board a new trick? The Pascal source and build tools are in
the companion repository. Try your first change on Dev and call in to see it
as a caller would. [PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source)
