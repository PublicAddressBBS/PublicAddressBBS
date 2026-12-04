# Public Address BBS

Public Address is Colen Garoutte-Carson's bulletin board system for the
classic Macintosh. The sysop has a Mac desktop full of windows for ports,
callers, and preferences. Callers get a terminal where they can read the
news, trade files, leave mail, or pull the sysop into a chat. With Redux
you can run that board under Mac OS 9 again, and there's Pascal source
for the modules if you want to see how a part of it works.

## Pick a download

| What you've got | What to download |
| --- | --- |
| A working Mac OS 9 installation | Open [Public Address Redux v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1) with StuffIt Expander on the Mac. It contains the BBS, modules, drivers, and transfer protocols. |
| A Windows PC | Get the [QEMU environment](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1). The disk already has Mac OS 9 and two copies of the board. You'll need QEMU for Windows to boot it. |

On the prepared Mac, **Prod** is the board that opens at startup. Give it a
moment, set your ANSI terminal to Telnet, and call `127.0.0.1` on port
`2323`. When the welcome screen says `<Name of your BBS goes here>`, you're
in the right place. You can replace that line in the welcome files once
you've settled on a name. For now, enter `NEW` at the login prompt and
pick yourself a handle.

The operator's guide takes you through that first call, naming the board,
and getting back to the Mac desktop once it's running in the background.
If you took the StuffIt route, start with the installation section.
[Running Your BBS](running-your-bbs.md)

## Around the board

- **The Mac files.** Browse the welcome screens, modem drivers, and other files that go into the StuffIt download. [Inside the distribution](release/readme.md)
- **The Windows side.** Set up the desktop shortcut, find your VNC password, or let Windows start the Mac when the machine boots. [Running the Mac](environment/readme.md)
- **The Pascal source.** Dev is a second board for trying your changes while Prod takes calls. The source README walks through changing a line in ChatRoom and seeing it in your terminal. [PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source)
