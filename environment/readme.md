# Running the Mac

These scripts run the Public Address guest on Windows. Keep the downloaded
template untouched and point the scripts at a working copy. The disk belongs
to the separate environment release, not this repository.

Install QEMU for Windows, then run from this repository:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\environment\New-Environment.ps1 -DiskPath 'D:\BBS\disk-0.qcow2' -DesktopShortcut
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Start-VM.ps1"
```

Use `-QemuPath` if QEMU is not under `C:\Program Files\qemu`. Configuration
goes in `%LOCALAPPDATA%\PublicAddressVM`. Setup generates a private VNC password
in `vnc-password.txt` there. It does not copy the disk or start a service.

| Script | Job |
|--------|-----|
| `New-Environment.ps1` | Validate paths and ports, generate local configuration and credentials, optionally create a desktop shortcut. |
| `Environment.ps1` | Read configuration and assemble the shared QEMU command line. |
| `Start-VM.ps1` | Start the guest with a screen, or use `-Headless` and VNC. |
| `Install-Service.ps1` | Install a protected WinSW service and SYSTEM watchdog task. Requires administrator rights. |
| `Watch-BBS.ps1` | Check QEMU and the Prod login prompt, then recover failed guests. |
| `Verify-Release.py` | Check the expanded release against its fork and Finder metadata manifest. |
| `receivers/*.bin` | Native MacBinary applets for manual Dev and Prod deployment. Expand on the Mac. |

## Ports and separate instances

Defaults: Prod `2323`, Dev `5555`, VNC `5901`, QMP `49179`, all on localhost.
`-TelnetAddress 0.0.0.0` exposes **Prod only** on other interfaces; configure
the firewall before admitting callers. Dev, VNC and QMP remain private.
Use a VPN or SSH tunnel for remote console access.

For another instance, supply `-ServiceName`, `-OutputDirectory`, `-ProdPort`,
`-DevPort`, `-VncPort`, and `-QmpPort`. Give it a separate working disk and four
unused ports. Guest sockets stay at Prod 23 and Dev 5555.

The local `environment.json` holds these settings. The service uses a protected
copy under `%ProgramFiles%\<ServiceName>`. Change its configuration and XML
command line together while stopped; changing the launcher copy alone does
not update an installed service.

## Install the service

Finish account setup and check both BBS installations. Shut down the Mac before
switching from the desktop launcher to the service. In administrator PowerShell:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Install-Service.ps1" -Enable
```

Without `-Enable`, the service is installed disabled. With it, the service
starts immediately and at Windows boot. Existing services and tasks are never
overwritten. The installer downloads [WinSW 2.12.0](https://github.com/winsw/winsw/releases/tag/v2.12.0)
and verifies its pinned SHA-256.

The watchdog starts **paused**. Check VNC, Telnet and Prod autostart, then resume:

```powershell
Remove-Item -LiteralPath "$env:ProgramData\PublicAddressVM\maintenance"
```

Create that marker again before planned maintenance. The task runs at boot
and once a minute. A missing QEMU process triggers recovery. Three failed BBS
checks after a three-minute boot grace period trigger a powerdown request and
service restart. It requires the real `USERNAME` prompt; an open TCP socket
does not establish health. A three-minute cooldown prevents restart loops.
An unrelated VM does not suppress this instance's recovery.

State and logs are in `%ProgramData%\PublicAddressVM`. Substitute your service
name when using another instance.

## Deploying modules

Compiler and receiver source live in
[PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source).
Start the Windows deployment listener first, then manually launch the matching
guest receiver. Receivers never belong in Startup Items.

The prepared guest already has both applets. For your own guest, transfer
`receivers/PA Module Receiver.bin` and `receivers/PA Prod Receiver.bin`, expand
them with StuffIt Expander and keep the resulting applications on the desktop.
These use QEMU's host address `10.0.2.2`, Dev broker 18082 and Prod broker 18083.
For a different host or broker port, use `Prepare-Guest.ps1` in the source
repository to generate and compile matching receiver source.

The build/deploy wrapper holds a maintenance lease for `PublicAddressVM`.
For another instance, set `watchdogDirectory` in each applicable source target
to its runtime directory, such as `%ProgramData%\PAReduxTest`. Environment
variables are expanded. The lease releases even after a deployment error.

See [Running Your BBS](../running-your-bbs.md) for installation and operation.

## Guest pointer driver

The prepared guest uses [USB Tablet INIT pre-release 5](https://github.com/kanjitalk755/macos9-usb-tablet/releases/tag/pre-release5)
by kanjitalk755, installed in System Folder:Extensions. Its
[MIT notice](licenses/USBTabletINIT-MIT.txt) accompanies the environment.
The launcher supplies `-device usb-tablet`; keep `-machine mac99` without
`via=pmu`. This is the extension-based driver, not a firmware-loader setup.

The clean base comes from [UTM's Mac OS 9.2.1 release](https://github.com/utmapp/vm-downloads/releases/tag/mac-os-9.2.1).
Release checksums identify the final prepared disk, separately from that base.

## Release checks

The clean installation was tested on disposable copies: first accounts and
logins on both boards, VNC authentication and pointer alignment, native receiver
deployment, and automatic recovery from a stopped BBS and a stopped VM.
The independent StuffIt installation also passed registration and login.
See [the validation record](validation.md) for the executed checks and scope.
