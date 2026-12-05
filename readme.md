# Public Address 1.1 (Preservation of Apple 68k/Classic)

Public Address is Colen Garoutte-Carson's bulletin board system for the
classic Macintosh. The sysop has a Mac desktop full of windows for ports,
callers, and preferences. Callers get a terminal where they can read the
news, trade files, leave mail, or pull the sysop into a chat.

Public Address 1.1 brings the last recovered classic release, **v1.0b4d6**,
back into service under Mac OS 9. The modules have Pascal source again,
including the ones that survived only in compiled form. In 1.1 we added
`/help` to ChatRoom and gave the board a choice of welcome screens. The
ANSI main menu now shows the keys for ChatRoom, Hier Browser and Feedback.
You can read about both 1.1 and its successor, Public Address 2.0, at the
[Public Address project](https://github.com/PublicAddressBBS).

## Pick a download

| What you've got | What to download |
| --- | --- |
| A working Mac OS 9 installation | Open the [Public Address 1.1 StuffIt archive](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1) with StuffIt Expander on the Mac. It contains the BBS, modules, drivers, and transfer protocols. |
| A Windows PC | Get the [QEMU environment](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1). The disk already has Mac OS 9 and two copies of the board. You'll need QEMU for Windows to boot it. |

On the prepared Mac, **Prod** is the board that opens at startup. Give it a
moment, set your ANSI terminal to Telnet, and call `127.0.0.1` on port
`2323`. You'll see one of three Public Address welcome screens before the
board asks for your name. Enter `NEW` and pick yourself a handle. Once
you've settled on a name for the board, you can put your own artwork in
the rotation.

The operator's guide takes you through that first call, naming the board,
and getting back to the Mac desktop once it's running in the background.
If you took the StuffIt route, start with the installation section.
[Running Your BBS](running-your-bbs.md)

## Around the board

- **The Mac files.** Browse the welcome screens, modem drivers, and other files that go into the StuffIt download. [Inside the distribution](release/readme.md)
- **The Windows side.** Set up the desktop shortcut, find your VNC password, or let Windows start the Mac when the machine boots. [Running the Mac](environment/readme.md)
- **The Pascal source.** Dev is a second board for trying your changes while Prod takes calls. The source README walks through changing a line in ChatRoom and seeing it in your terminal. [PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source)
