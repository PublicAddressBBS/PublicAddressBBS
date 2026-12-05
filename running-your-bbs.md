# Running Your Public Address BBS

For the first call, give yourself a good view of both ends of the line.
Leave Public Address open on the Mac desktop and open your favourite ANSI
terminal alongside it on Windows. When you connect, you'll see the port
pick up the call on the Mac and the board ask for your name in the terminal.
That's a handy arrangement to keep while you're setting up. When a prompt
looks odd to a caller, you can see exactly which prompt they mean.

You'll find two copies of the board in the prepared setup. **Prod** is the
one your callers use. **Dev** has its own users, messages and preferences,
so you can spend an evening getting a menu just right while people are
still using the old one on Prod.

## On This Page

- [Installation](#installation)
- [Configuring Public Address](#configuring-public-address)
- [Setting Up the Services and Watchdog](#setting-up-the-services-and-watchdog)
- [Configuring VNC](#configuring-vnc)
- [Setting Up Your Build Environment](#setting-up-your-build-environment)
- [How to Deploy](#how-to-deploy)
- [Keeping Your Board Safe](#keeping-your-board-safe)
- [Troubleshooting](#troubleshooting)

## Installation

### Choose Your Starting Point

If you already have a networked Mac OS 9 guest, get the StuffIt archive
and follow the Finder instructions below. [Public Address Redux v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1)

If you're starting from Windows, get the prepared Mac OS 9 disk and skip
ahead to [Starting from the Prepared Image](#starting-from-the-prepared-image).
The BBS, its Telnet ports and both deployment receivers are already set up.
[QEMU Environment v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1)

### Install into Your Own Guest

Transfer `publicAddress-redux-v1.1.sit` to the Mac and open it there with
StuffIt Expander. Classic Mac applications keep part of their contents in
a resource fork, which StuffIt restores when it unpacks the archive.

1. In Finder, create a folder called **PublicAddress** on the desktop, with
   two folders inside it called **Prod** and **Dev**.
2. Copy the *contents* of the expanded archive folder into each. When you
   open Prod, you should see the application alongside **Files** and
   **Modules**. If all you see is another enclosing folder, go down one
   level and move its contents up.
3. Leave the Prod application named **Public Address (FAT)**. Rename the
   application in Dev to **Public Address Dev**. You'll appreciate the
   distinction the first time both appear in the Mac's application menu.

```text
PublicAddress:
    Prod:
        Public Address (FAT)
        Files:
        Modules:
        ...other distribution files...
    Dev:
        Public Address Dev
        Files:
        Modules:
        ...other distribution files...
```

Keep two complete sets of files, including separate copies of the
preferences and user data. Next, [set the Telnet ports](#set-the-telnet-ports)
so you can call each board by its own number.

### Starting from the Prepared Image

Install QEMU for Windows with its PowerPC emulator, then expand
`publicAddress-qemu-v1.1.zip`. Keep a spare copy of `disk-0.qcow2` and
choose a home for your working disk. This is the disk that will hold your
callers' accounts and messages as the board grows.

From the extracted ZIP directory, run these commands in PowerShell. Give
the first command the actual path to your working disk.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\environment\New-Environment.ps1 -DiskPath 'D:\BBS\disk-0.qcow2' -DesktopShortcut
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Start-VM.ps1"
```

Setup creates the desktop shortcut and your own VNC password. The second
command boots the Mac. Prod opens through its Startup Items alias. Once
its MacTCP/Telnet port is waiting for a caller, you're ready to
[make your first call](#make-your-first-call). Leave Dev closed for now.
For a different QEMU path or Windows port, see the [launcher options](environment/readme.md).

## Configuring Public Address

### Set the Telnet Ports

If you're configuring your own Mac, start with Prod. Windows answers the
Telnet call and QEMU passes it along to the guest. With the usual setup,
you dial **2323** in your Windows terminal while Public Address listens
on **23** inside the Mac. Dev uses **5555** on both sides.

| Board | Socket in Public Address | Port on Windows | Build target |
|-------|--------------------------|-----------------|--------------|
| Prod | 23 | 2323 | `prod` |
| Dev | 5555 | 5555 | `local-dev` |

In Public Address's port window, select the MacTCP/Telnet port. If you need
to create one, use **Ports > Add Port**. With the port closed and no callers
on it, open **Ports > Port Prefs** and set **Network socket** to the Mac
socket in the table. Save the preferences and reopen the port, or quit and
relaunch the application. Once Prod shows it is waiting, repeat for Dev.

If you assemble the QEMU command line yourself, add these forwards to its
existing user-network options and restart the VM for them to take effect.

```text
hostfwd=tcp:127.0.0.1:2323-10.0.2.15:23
hostfwd=tcp:127.0.0.1:5555-10.0.2.15:5555
```

These addresses give you a board you can call from your Windows PC. When
you're ready to invite callers from other machines, configure the Prod
listen address and firewall for the network you intend to serve. Keep Dev,
VNC, QMP and the deployment listeners private. [Windows network setup](environment/readme.md#ports-and-separate-instances)

### Make Your First Call

In your BBS terminal's dialing directory, add **Public Address Prod** as a
Telnet entry for `127.0.0.1`, port `2323`. Add **Public Address Dev** on
port `5555` while you're there. Seeing the board's name in the directory
beats trying to remember which port you dialled last time.

1. **Call Prod.** When the terminal shows `USERNAME`, enter `NEW` and pick
   a handle. Answer the registration questions, select ANSI if your terminal
   supports it, and enter your password twice. On a fresh board you'll see
   that Public Address has assigned you user number 1.
2. **Leave the sysop a note.** If the feedback editor opens, this is a
   convenient place to tell your future self how that first call looked.
   You can also type `/ABORT` to skip the note. Continue to the main menu,
   press **G** for Goodbye, and confirm the disconnect.
3. **Call back using your handle.** Your password should take you through
   to the main menu with the screen settings you chose. If you want a
   second place to experiment, open **Public Address Dev** on the Mac
   and call the Dev entry. You'll register there separately.

### Make the Board Yours

If you fancy drawing your own welcome screen, look in the board's
**Files** folder. Both downloads come with three designs. Each has a
colour version for ANSI callers and a plain version of the same drawing.
**WelcomeText** picks one at random from the right set on each call.

To add your own pair, put **ANSI Welcome 4** and **ASCII Welcome 4** in
**Files**. Use a space before the number and leave off the extension. The
numbers can have gaps. The plain screens use IBM PC (CP437) block characters,
so use that encoding if you edit them on a modern computer. If you've
chosen your own welcome filenames in the module preferences, add the
numbers to those names in the same folder.

If you'd prefer one greeting every time, move the numbered files out of
**Files** and edit **ANSI Welcome** and **ASCII Welcome**. The board uses
the unnumbered file whenever it finds no numbered screens for that mode.

Under **Sysop > System Preferences**, check the settings your callers
will start with, including access and call limits. Open **Sysop > User List**, find the handle
you just registered, and give your own account the privileges you want.
User number 1 tells you who called first. Access is a separate setting.

## Setting Up the Services and Watchdog

When Windows starts unattended there are two jobs to take care of. Windows
has to boot the Mac, and the Mac has to open Public Address. You can check
each from the desktop before you leave the board to look after itself.

### Let Prod Start with the Mac

The prepared image already has an alias named **Public Address Prod** in
**System Folder:Startup Items**. On your own guest, make that alias in
Finder from **PublicAddress:Prod:Public Address (FAT)** and place it in
Startup Items. Start Dev by hand when you need it. The two deployment
receivers also stay on the desktop for manual use.

If you replace the Prod application, remake its startup alias. Finder is
quite good at following an application you've moved. That includes the
old copy you carefully put away in a backup folder.

### Run QEMU as a Windows Service

After checking that you can start the Mac with the launcher and call Prod,
shut down Mac OS 9 and wait for QEMU to exit. The service will open the same
working disk, so only one launcher can own it at a time. If you're using
your own disk, set up the launcher first as described under
[Starting from the Prepared Image](#starting-from-the-prepared-image).

Run this command from an administrator PowerShell window.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Install-Service.ps1" -Enable
```

The installer starts **PublicAddressVM** and sets it to start at Windows
boot. QEMU runs in the background. You can watch the Mac come up over
[VNC](#configuring-vnc), then call Prod as usual. With the defaults, its
Windows port is 2323, Dev is 5555, VNC is 5901, and QMP is 49179.

### Add the Watchdog

The service installer also sets up **PublicAddressVM Watchdog**, a Windows
scheduled task running as SYSTEM at startup and once a minute. It begins
paused, giving you time to check the first boot. When Prod is taking
calls, remove the pause file to let the watchdog take over.

```powershell
Remove-Item -LiteralPath "$env:ProgramData\PublicAddressVM\maintenance"
```

The watchdog makes the same distinction a caller would. QEMU can be
running while Public Address is sitting at a dialog, so it connects to Prod
and waits for `USERNAME`. As soon as it sees the prompt, it hangs up and
clears the failure count without logging into an account.

If QEMU is gone, the watchdog requests a service restart on that check.
If the Mac is still running but Prod fails three checks in a row, the
watchdog requests guest powerdown and restarts the service. A fresh boot gets
three minutes to settle, and a three-minute cooldown separates recovery
attempts. Recovery restarts the **whole Mac**, which drops any callers on
either board. Prod opens again automatically. Reopen Dev when you need it.

### Allow an Unattended Restart

After a rough shutdown, Disk First Aid can finish checking the disk and
then wait for somebody to click a confirmation. As far as a caller is
concerned the board is still down, because Finder hasn't reached Startup
Items yet.

On the prepared image, **Check disk if computer was shut down improperly**
is cleared under **Apple menu > Control Panels > General Controls**. Use
that setting if you want the same unattended behaviour on your own guest.
It disables the automatic check itself. Disk First Aid is still there for
manual checks, and a normal Mac shutdown is still the way to end planned
maintenance.

### Pause for Maintenance

If you mean to take the board down, tell the watchdog before you quit Prod.
Create its pause file in PowerShell, then remove it after you've called the
board and checked that it's back.

```powershell
# Before taking the board down
Set-Content C:/ProgramData/PublicAddressVM/maintenance 'Planned maintenance'

# After the board is back
Remove-Item C:/ProgramData/PublicAddressVM/maintenance
```

The build tools hold a separate lock during a local deployment. If you
intend to keep the board down afterwards, use the pause file as well. To
see the last check or find out why a restart occurred, look at the service
state and the watchdog's log.

```powershell
Get-Service PublicAddressVM
Get-Content C:/ProgramData/PublicAddressVM/watchdog-state.json
Get-Content C:/ProgramData/PublicAddressVM/watchdog.log -Tail 20
```

## Configuring VNC

VNC is how you get back to Finder when the Mac is running as a Windows
service. QEMU supplies the VNC server, and the setup script puts your
generated password in `%LOCALAPPDATA%\PublicAddressVM\vnc-password.txt`.
Keep that file private.

In Remote Desktop Manager, add a **VNC** connection to `127.0.0.1`, port
`5901`. Leave the username blank and use the password from the file.
Once connected, try opening the Apple menu and selecting an icon on the
far side of the screen. Both clicks should land right under the pointer.

If you're building your own launcher, QEMU display `:1` gives you TCP port
5901. Supply the path to your private password file in place of the example.

```text
-object secret,id=vncpass,file="C:\YourPrivateConfig\vnc-password.txt"
-vnc 127.0.0.1:1,password-secret=vncpass
```

The prepared image uses **USB Tablet INIT pre-release 5** with QEMU's
`-machine mac99` and `-device usb-tablet`. On your own Mac OS 9 disk,
put the extension in **System Folder:Extensions**, use the same machine
settings without `via=pmu`, and give the Mac a cold boot.

## Setting Up Your Build Environment

Suppose a caller has found ChatRoom and can't remember how to page a
friend. The line they see when they type `/help` is plain text in a
Pascal procedure called `ShowHelp`. You can change that line on Windows
and see the result on Dev in a single call.

Clone the source repository on Windows and open its folder in VS Code.

```powershell
git clone https://github.com/PublicAddressBBS/PublicAddressBBS-source.git
cd PublicAddressBBS-source
```

If this PC doesn't have Git yet, expand the source repository's ZIP and
open that folder instead. From the repository root, run the setup script.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\cross-build\Install-DevEnvironment.ps1
```

Setup installs the missing Windows tools, prepares MPW Pascal, and checks
a build. Open a new terminal if setup asks you to refresh your PATH. In
`modules/ported/ChatRoom.p`, find `ShowHelp` and change the words
`Page an online user.` to an example a caller can actually type, such as
`Try /page Alex Are you around?` Keep the text between the Pascal quotes.

Save your edit and build ChatRoom from a PowerShell 7 terminal.

```powershell
./build.ps1 Build -Module ChatRoom
```

The package lands in `cross-build/out` with its code and Mac resources
together. The Mac can be off while you work. Use `./build.ps1 Status` to
check what has changed, or `./build.ps1 Build` to build the full module set.
The Public Address application itself has its own [host build instructions](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md#host-release).

## How to Deploy

### Prepare the Receivers Once

Look on the prepared Mac desktop for **PA Module Receiver** and **PA Prod
Receiver**. The first installs modules on Dev, the second on Prod. If
you're using this image with the default Windows ports, you're ready to
[try your change on Dev](#try-a-change-on-dev).

On your own guest, expand the supplied MacBinary applets with StuffIt
Expander and keep the resulting applications on the desktop. The receivers
connect back to Windows at `10.0.2.2`, QEMU's address for the host when
using its built-in user networking. [Receiver files and ports](environment/readme.md#deploying-modules)

If you've chosen a different broker address or port, use the source
repository to generate a matching receiver. Start with Dev.

```powershell
./cross-build/Prepare-Guest.ps1 -Target local-dev
```

Transfer `cross-build/out/bootstrap/Receiver.txt` to Mac OS 9. Open the text
in Script Editor, compile it, and save it as an **Application** with
**Stay Open** selected. Name it **PA Module Receiver**. Once you've saved
Dev, repeat with `-Target prod` and save it as **PA Prod Receiver**. Windows
reuses the output directory each time you generate receiver source.

You can add `-Serve` to offer the generated source to the guest at
`http://10.0.2.2:18084/`. Stop that temporary server with Ctrl+C when you're
done. For daily use the Windows deployment listener is on **18082** for Dev
and **18083** for Prod. Start it before opening the matching receiver.
Both receivers stay out of Startup Items.

### Try a Change on Dev

In the source repository on Windows, start the deployment for ChatRoom.
Deploy also builds the module if you've edited it since the last build.

```powershell
./build.ps1 Deploy -Target local-dev -Module ChatRoom
```

When the terminal says `Host listening on port`, switch to the Mac, quit
**Public Address Dev**, and open **PA Module Receiver**. The receiver needs
Dev's files closed while it backs up the old module and installs the new
one. Open only the receiver for the board you're updating.

Once Deploy reports completion and both the receiver and URL Access
Scripting have quit, reopen Dev and call `127.0.0.1:5555`. Enter ChatRoom
and type `/help`. There should be your new wording beside the page command,
right where the next caller will need it.

In VS Code, **Ctrl+Shift+B** runs Deploy for the configured target, which
defaults to Dev. To select just ChatRoom, use the command above.

### Promote the Change to Prod

Before replacing a module on a customised board, check whether it keeps
any of your settings. The next section covers saving those. When you're
ready to put ChatRoom on the callers' board, choose a quiet moment and
start the same deployment with the Prod target.

```powershell
./build.ps1 Deploy -Target prod -Module ChatRoom
```

Wait for the Windows listener, quit **Public Address (FAT)** on the Mac,
and open **PA Prod Receiver**. When the installation has finished and the
receiver and URL Access Scripting have quit, restart Prod and call port
2323 to check the change. If you created a maintenance pause file,
remove it once Prod is answering.

Omit `-Module` to check the full set. Deploy sends changed packages,
packages the receiver has never acknowledged, and modules missing from
the guest. If you restored an older snapshot or swapped files by hand,
use `-Redeploy` to send the selected packages again. The inventory sees
a file with the expected name even if it contains yesterday's version.

### Preserve Your Settings

Some modules store their menus and preferences inside the module file.
If you've spent an evening arranging the main menu, installing a fresh copy
of that module can put the stock menu back. Export your customised module
and capture its settings for that board before rebuilding. [Keep local settings](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md#keep-local-settings)

Normal deployments update modules. To replace the Public Address application
or its splash screen, follow the separate procedure for installing a host
release with the BBS closed. [Host release instructions](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md#host-release)

## Keeping Your Board Safe

Once callers have registered and left messages, your working disk holds
the only copy of those accounts and conversations unless you've made a
backup. Back up the whole BBS installation, including the user files,
message bases and module preferences. Keep your Pascal changes and the
settings you've captured on Windows, too.

For a full VM backup, pause the watchdog, quit both boards, shut down the
Mac normally, and wait for QEMU to exit before copying the disk. Store the
copy somewhere apart from the working disk, restart the service, and resume
monitoring once Prod answers. Try a restore on a separate copy. When you
upgrade, keep the board's data and settings with the installation.

## Troubleshooting

| What you see | Where to look |
|---|---|
| The terminal connects and then goes blank or drops the call | Check the port window in Public Address. The correct board should be running, its MacTCP port open, and its socket should match the guest side of the QEMU forward. |
| Prod answers but Dev doesn't | Open **Public Address Dev** on the Mac. Check Dev's socket and Windows forward, both 5555 by default. |
| The Windows service is running but you can't log in | Connect over VNC. Did Finder start the right Prod application, or is a dialog waiting for an answer? |
| The watchdog restarts the Mac during maintenance | Create the pause file before quitting Prod. For deployments to a custom service, check its target's watchdog directory. |
| The watchdog leaves a dead board alone | Read `watchdog.log` for the last decision. Check the task, service permissions, a leftover pause file, or an interactive QEMU using the same disk. |
| The receiver waits and eventually times out | Check the port Windows is listening on, the guest receiver you launched and the address it uses to reach Windows. Quit the target BBS before opening its receiver. |
| Windows reports a deployment error | Read `Deploy Receiver:receiver-error.txt` and `session.txt` in the guest before starting another session. |
| The VNC pointer misses what you click | Check the guest tablet extension and QEMU's `usb-tablet` device, then cold boot. |
| A reboot stops at Disk First Aid | Check the improper-shutdown setting in General Controls if you want the Mac to recover unattended. |
