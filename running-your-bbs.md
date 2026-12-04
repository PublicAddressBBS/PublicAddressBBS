# Running Your Public Address BBS

The easiest way to get to know your new board is to be its first caller.
With Public Address Redux v1.1 running on the Mac, you can connect from a
Telnet client, register a handle, and see the same welcome screen and
main menu your callers will see. Leave yourself a message while you're
there. It gives you something to look for when you call back.

Once you can log in again, you've got a working board to build on. The
rest of the guide covers running it in the background on Windows and
setting up a separate Dev board for your own changes.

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

Choose one of the two downloads:

| Download | Use it when |
|----------|-------------|
| [publicAddress-redux-v1.1.sit](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1) | You already have a working Mac OS 9 installation and want to add the BBS. |
| [publicAddress-qemu-v1.1.zip](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1) | You want to start with the guest, BBS folders and receivers already set up. |

Already running the prepared image? The ports are set. Jump ahead to
[Make Your First Call](#make-your-first-call), then give the board a name under
**Sysop > System Preferences**.

### Install into Your Own Guest

You need a bootable Mac OS 9 guest with networking, a compatible StuffIt
expander, and a way to transfer the archive into it. Windows runs the emulator;
the Mac does the unpacking.

1. Transfer the BBS archive into Mac OS 9 and expand it there.
2. On the Mac desktop, create a folder named **PublicAddress**. Inside it,
   create **Prod** and **Dev**.
3. Put a complete copy of the expanded distribution in each folder. The BBS
   application, `Files` and `Modules` must be directly inside Prod or Dev,
   rather than inside another enclosing distribution folder.
4. Name the Prod application **Public Address (FAT)** and the Dev application
   **Public Address Dev**. Distinct application names let you select the right
   running copy when both are open.
5. Keep each installation's files together. Dev gets its own preferences,
   users and message data; do not point it at Prod's live data.

Your Mac desktop should contain:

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

Prod is where your callers land. Dev is where you can try a new welcome
screen, move a menu around, and see what happens. Give each board its own
port so you can call them both.

### Starting from the Prepared Image

Expand the environment ZIP into a working directory. Keep a separate untouched
copy of its disk. The image has the Prod and Dev folders above, the Redux
application, and both deployment receivers. Install QEMU for Windows, then use
the [environment setup](environment/readme.md) to point the launcher at your
working disk and generate your own VNC password. Set up your BBS identity and
accounts before inviting callers.

Prod starts with Mac OS 9. Start Dev manually. Neither deployment receiver
runs at startup.

## Configuring Public Address

### Set the Telnet Ports

You'll see one port in Public Address and another in your terminal. QEMU
passes the call from the Windows port to the Mac socket in this table.

| Installation | Mac guest socket | Windows listening port | Build target |
|--------------|------------------|------------------------|--------------|
| Prod | `23` | `2323` | `prod` |
| Dev | `5555` | `5555` | `local-dev` |

Configure one installation at a time:

1. Open its Public Address application.
2. Select its MacTCP/Telnet port in the BBS port window. If there is no suitable
   port yet, use **Ports > Add Port** to configure one.
3. Use **Ports > Port Prefs** and set the TCP **Network socket** to the value
   in the table. Make this change while that port has no callers and is closed.
4. Save the preferences and reopen the port, or quit and relaunch that BBS.
5. Check that it is waiting for a connection, then repeat for the other copy.

For QEMU user networking, the corresponding forwarding rules are:

```text
hostfwd=tcp:127.0.0.1:2323-10.0.2.15:23
hostfwd=tcp:127.0.0.1:5555-10.0.2.15:5555
```

These belong in the launcher's existing user-network configuration. Keep its
other network options. Changing Public Address's socket alone does not update
QEMU's forwarding rule, and changing the forwarding rule requires a VM restart.

The examples listen on the Windows computer only. To admit callers from another
machine, deliberately configure the intended host interface and firewall rule.
Keep Dev, VNC, QMP and deployment listeners private; expose only the BBS service
you intend callers to reach.

### Make the Board Yours

Open **Sysop > System Preferences** and give the board a name. Set your
sysop identity, new-user access and call limits while you're there.
After your first call, open **Sysop > User List** to check your new account
and give it the access you want.

### Make Your First Call

Create two entries in your ANSI-capable BBS terminal:

| Entry | Host | Port |
|-------|------|------|
| Public Address Prod | `127.0.0.1` | `2323` |
| Public Address Dev | `127.0.0.1` | `5555` |

1. Open Public Address on the Mac and connect your terminal.
2. At `USERNAME`, type `NEW` and pick a handle. Answer the setup questions,
   choose ANSI if your terminal supports it, and enter your password twice.
   On a fresh board, that gives you user number 1. If the board asks for
   feedback, you can leave a note or type `/ABORT` to move on.
3. At the main menu, check that the colours look right and the keys do what
   you expect. Press **G** for Goodbye and confirm.
4. Call back and sign in with your new handle. When you're ready to try Dev,
   start its application and register there too. Each board keeps its own
   accounts.

## Setting Up the Services and Watchdog

Once you can call both boards, you can leave Prod running while you get on
with the rest of your day. Windows can start the Mac for you, and the
watchdog can bring it back if the board stops answering.

### Let Prod Start with the Mac

In Finder, make an alias to the application in `PublicAddress:Prod:` and place
it in **System Folder:Startup Items**. Name the alias **Public Address Prod**.
Leave Dev out of Startup Items.

Check the alias after replacing or moving the Prod application. An alias can
continue following an old application moved into a backup folder. Recreate it
against the installed application when replacing the host.

### Run QEMU as a Windows Service

The tested arrangement uses a Windows service named **PublicAddressVM**, with
WinSW supervising QEMU. It runs automatically and uses `-display none`, so no
QEMU desktop window needs to stay open. VNC still provides the Mac screen.

Prepare your working disk with the portable setup script:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\environment\New-Environment.ps1 -DiskPath 'D:\BBS\disk-0.qcow2' -DesktopShortcut
```

It writes local configuration and a new VNC password under
`%LOCALAPPDATA%\PublicAddressVM`. After checking manual startup, shut down the
Mac and run the following in an administrator PowerShell window:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Install-Service.ps1" -Enable
```

The watchdog starts paused. Verify Prod autostart and a Telnet connection,
then remove `%ProgramData%\PublicAddressVM\maintenance`. See
[the environment instructions](environment/readme.md) for custom paths,
separate instances and the individual scripts.

The service and desktop launcher must agree on these settings:

| Setting | Reference setup |
|---------|-----------------|
| Service name | `PublicAddressVM` |
| Startup type | Automatic |
| QEMU executable | `qemu-system-ppc.exe` |
| Disk | Your working QCOW2 image, with an explicit working directory |
| Prod forward | Windows `2323` to guest `23` |
| Dev forward | Windows `5555` to guest `5555` |
| Private QMP control socket | `127.0.0.1:49179` |
| Private VNC listener | `127.0.0.1:5901` |

Install the service with administrator rights. Start it, connect through VNC,
and check that Mac OS 9 boots and Prod opens by itself. Then make a terminal
connection. Do not run the desktop launcher against the same disk while the
service is using it.

### Add the Watchdog

The **PublicAddressVM Watchdog** scheduled task runs as SYSTEM at startup
and every minute. Its protected PowerShell script lives under
`C:\Program Files\PublicAddressVM`. State and logs live under
`C:\ProgramData\PublicAddressVM`.

It checks that QEMU is running and makes a short call to Prod. When it sees
`USERNAME`, it hangs up. Your caller accounts and quotas stay out of it.

| Observation | What happens |
|-------------|--------------|
| Service or its QEMU process is absent | Recovery is requested on that check. |
| Prod answers | The failure count resets. |
| Prod fails three consecutive checks | The watchdog requests guest powerdown, then restarts the VM service. |
| Guest has just started | A three-minute boot grace allows startup to finish. |
| A restart has just been attempted | A three-minute cooldown limits repeated recovery attempts. |
| Maintenance or deployment is active | Recovery pauses. |

Only Prod is monitored. A recovery restarts the whole guest, so it also
interrupts Dev and any active callers. There is no resident guest API in this
setup that restarts just the BBS. Deployment receivers are separate tools and
must stay out of Startup Items.

The installer starts with recovery paused so you can make a call and check
that the board is ready. When you test recovery, call in again after the
restart and look for the login prompt.

### Allow an Unattended Restart

Mac OS 9 can stop after an improper shutdown at a Disk First Aid confirmation,
even after verification finishes successfully. That prevents the Prod startup
alias from running.

The reference setup opens **Apple menu > Control Panels > General Controls**
and clears **Check disk if computer was shut down improperly**. This disables
the automatic disk check itself. It is not a separate switch for hiding the
confirmation. Disk First Aid remains available for manual checks.

If you keep automatic checks enabled, plan for manual intervention after an
improper shutdown. The prepared environment has automatic disk checks disabled.
Always shut down normally for planned maintenance.

### Pause for Maintenance

On a machine with the watchdog installed:

```powershell
# Pause before intentionally stopping the BBS or VM.
Set-Content C:/ProgramData/PublicAddressVM/maintenance 'Planned maintenance'

# Resume after the board is running again.
Remove-Item C:/ProgramData/PublicAddressVM/maintenance
```

The build/deploy command also holds a temporary maintenance lock while it works
with a local guest. For a longer maintenance session, use the marker above;
that keeps recovery paused after the deployment command finishes.

To inspect the service and watcher:

```powershell
Get-Service PublicAddressVM
Get-Content C:/ProgramData/PublicAddressVM/watchdog-state.json
Get-Content C:/ProgramData/PublicAddressVM/watchdog.log -Tail 20
```

## Configuring VNC

VNC gives you the Mac desktop while QEMU runs headless. The VNC server is part
of QEMU on Windows; this setup does not install a VNC server inside Mac OS 9.

The reference launcher uses a private password file and these QEMU options:

```text
-object secret,id=vncpass,file="C:\YourPrivateConfig\vnc-password.txt"
-vnc 127.0.0.1:1,password-secret=vncpass
```

Replace the example path with your own. Set a new VNC password for your
installation and keep the password file out of Git and release downloads.
QEMU display `:1` corresponds to TCP port `5901`.

In Remote Desktop Manager, create a VNC entry with:

| Field | Value |
|-------|-------|
| Host | `127.0.0.1` |
| Port | `5901` |
| Username | Leave blank for this QEMU VNC setup |
| Password | The password you configured locally |

Save the entry and reconnect to confirm it works. A local VNC connection
controls the guest display; it does not replace a caller's Telnet connection.

For mouse alignment, the tested guest uses **USB Tablet INIT pre-release 5**
and QEMU's `-device usb-tablet` with `-machine mac99`. The tested configuration
does not use `via=pmu`. The prepared image includes the matching extension;
when building your own image, install it in **System Folder:Extensions** and
perform a cold boot before checking pointer alignment.

## Setting Up Your Build Environment

When you want to change what the board does, start with something you can
check in one call. The text ChatRoom shows for `/help`, for instance, lives
in `ShowHelp` in `modules/ported/ChatRoom.p`. Changing one line there gives
you a quick way to check that the edit you made on Windows is the one you
see when you call Dev.

Clone the development repository on Windows and open its folder in VS Code:

```powershell
git clone https://github.com/PublicAddressBBS/PublicAddressBBS-source.git
cd PublicAddressBBS-source
```

If Git is not installed yet, download and expand the repository's source ZIP
instead; the setup script below installs the missing development tools.

From that repository's root, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\cross-build\Install-DevEnvironment.ps1
```

Setup installs missing Git, PowerShell and VS Code tools, prepares the pinned
MPW Pascal toolchain, and checks a local build. The guest does not need to run
for compilation. Open a new terminal if setup asks you to refresh its PATH.

Edit the maintained Pascal in `modules/ported`. Then use PowerShell 7:

```powershell
./build.ps1 Status
./build.ps1 Build
./build.ps1 Build -Module ChatRoom
```

`Status` is an offline report of changes and prior deployments. `Build` compiles
and packages modules without contacting the guest. Output goes into
`cross-build/out`; it is generated locally and stays out of Git.

The compiler packages classic Mac resources and code into MacBinary files.
Use those packages and the receiver; dragging a Pascal source file into the
guest's Modules folder does not install a runnable module.

If you're working on the Public Address application itself, use the
separate host packaging steps. [Building and deploying](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md#host-release)

## How to Deploy

### Prepare the Receivers Once

The prepared image has **PA Module Receiver** and **PA Prod Receiver** on its
desktop. For your own Mac, expand the supplied MacBinary applets. If you
changed the Windows host address or deployment ports, generate a receiver
that matches. [Receiver setup](environment/readme.md#deploying-modules)

To generate the Dev receiver on Windows:

```powershell
./cross-build/Prepare-Guest.ps1 -Target local-dev
```

Transfer `cross-build/out/bootstrap/Receiver.txt` into Mac OS 9. Open its text
in Script Editor, compile it, and save it as an **Application** with **Stay
Open** selected. Name it exactly **PA Module Receiver**.

Repeat with `-Target prod` and save that application as **PA Prod Receiver**.
The default output folder is reused, so transfer/save the first generated
source before generating the second. Keep both applications on the desktop
or with their corresponding installations, outside Startup Items.

You can add `-Serve` to offer the source at `http://10.0.2.2:18084/` to the
QEMU guest. Stop that temporary server with Ctrl+C when finished.

The addresses have different jobs:

| Port | Purpose |
|------|---------|
| `2323` / `5555` | Caller connections to Prod / Dev |
| `18082` | Dev deployment listener on Windows |
| `18083` | Prod deployment listener on Windows |
| `18084` | Temporary receiver setup web server |

The guest fetches deployment jobs from Windows using `10.0.2.2` with QEMU's
user networking. The receiver initiates the connection. Windows cannot ask a
stopped receiver to launch itself.

### Try a Change on Dev

1. Save your Pascal changes. If you need a longer maintenance window, pause
   the watchdog first.
2. On Windows, run:

   ```powershell
   ./build.ps1 Deploy -Target local-dev -Module ChatRoom
   ```

3. When PowerShell reports `Host listening on port`, quit **Public Address
   Dev** on the Mac and open **PA Module Receiver**. It connects to the
   waiting listener and installs the module while Dev is closed. Keep
   **PA Prod Receiver** closed for this run.
4. Once Deploy finishes, wait for the receiver and URL Access Scripting
   to quit.
5. Reopen Dev and call `127.0.0.1:5555`. If you edited ChatRoom's help text,
   go into ChatRoom and type `/help` to check the new line.
6. Remove your maintenance marker when finished, if you created one.

The receiver checks that the target BBS is stopped, checks installed modules,
backs up files it replaces, and installs the new packages. The build command
sends changed, unacknowledged or missing modules. Saving a file in VS Code
does not deploy it; **Ctrl+Shift+B** runs the default Dev deployment task.

### Promote the Change to Prod

After testing Dev, repeat the same sequence with:

```powershell
./build.ps1 Deploy -Target prod -Module ChatRoom
```

Quit Prod and use **PA Prod Receiver**. Restart Prod as soon as the deployment
finishes and make a caller connection to port 2323. The deployment lock ends
when the command exits; an explicit maintenance marker remains until you remove it.

Omit `-Module` to check the complete module set. If you restored a VM snapshot
or replaced modules by hand, use `-Redeploy` to resend the selected packages.
Inventory checks establish presence, not an exact hash of the installed guest file.

### Preserve Your Settings

Modules can carry preferences and menu definitions in their resource forks.
Installing a new package can replace those settings. Capture your Dev and Prod
overrides before rebuilding a customized module; the build guide's
[Keep local settings](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md#keep-local-settings) section explains how.

A module deployment does not replace the Public Address host application or
update its splash. Host updates use the complete host package and their own
stopped-application installation step.

## Keeping Your Board Safe

Make a baseline backup once the board works, and make regular backups as it
gains users and messages. Back up the whole installation, including module
preferences, user data and message bases. Keep your source changes and local
deployment overrides too.

For a full VM backup, pause the watcher, quit both BBS applications, shut down
Mac OS 9, and wait for QEMU to exit before copying the disk image. Store the
backup somewhere separate from the working disk. Start the service and resume
monitoring afterwards.

Test a restore using a separate working copy. A fresh release image is an
installation template, not a backup of your board. When upgrading, keep your
existing data and settings instead of replacing the live installation with an
empty release tree.

## Troubleshooting

| Symptom | First things to check |
|---------|-----------------------|
| Connection opens, then closes or stays blank | Is the correct BBS running? Is its MacTCP port open? Does its guest socket match the QEMU forward? |
| Prod works but Dev does not | Dev must be running separately, with its own application name, socket 5555 and Windows forward 5555. |
| Service says Running but no BBS answers | Connect over VNC. Check guest startup, modal dialogs and the Prod Startup Items alias. |
| Watchdog restarts during maintenance | Create the maintenance marker before stopping the board. Confirm the deployment wrapper is holding its lock when deploying. |
| Watchdog never recovers | Check `watchdog.log`, the scheduled task, service permissions, a leftover maintenance marker, or another interactive QEMU process. |
| Receiver waits or times out | Start the host listener first, use the matching receiver, quit the target BBS, and check the broker address. |
| Deployment stops with an error | Read `Deploy Receiver:receiver-error.txt` and `session.txt` in the guest. Resolve the cause before starting a new receiver session. |
| VNC mouse does not line up | Check the guest tablet extension and QEMU USB tablet device, then cold boot. |
| Guest waits at Disk First Aid after recovery | Review the General Controls disk-check setting and your unattended-startup policy. |
