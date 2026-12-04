# Running the Mac on Windows

There are two ways to sit at this Mac. For the first boot, open it in a
window where you can watch Finder come up and Public Address start. Later,
when you'd rather have Windows mind the board, you can run the same disk
as a service and get back to the Mac desktop over VNC.

## Start in a window

Install QEMU for Windows and unpack the [environment download](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/qemu-v1.1).
Keep the original disk somewhere safe and make a working copy. In this
example the working disk lives at `D:\BBS\disk-0.qcow2`. Substitute your
path and run this from the extracted ZIP or the distribution checkout.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\environment\New-Environment.ps1 -DiskPath 'D:\BBS\disk-0.qcow2' -DesktopShortcut
```

If QEMU lives outside `C:\Program Files\qemu`, add `-QemuPath` with the
full path to `qemu-system-ppc.exe`. Setup writes the paths and ports to
`%LOCALAPPDATA%\PublicAddressVM\environment.json` and puts your new VNC
password in `vnc-password.txt` alongside it.

Double-click the **PublicAddressVM** shortcut, or open the Mac from PowerShell.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Start-VM.ps1"
```

In a Telnet terminal, call Prod at `127.0.0.1:2323`. In a VNC client, use
`127.0.0.1:5901`, leave the username blank, and enter the password from
setup. You can have both windows open at once. It makes a nice first test
to keep the Mac's port window in view while you call in from the terminal.

## Ports and separate instances

All four Windows ports listen on localhost by default. Callers use 2323
for Prod or 5555 for Dev. Port 5901 is the VNC console and 49179 is QEMU's
control port. To open Prod to other machines, use `-TelnetAddress 0.0.0.0`
during setup and allow the Prod port through your firewall. Dev, VNC and
QEMU control stay on localhost. For remote console access, use a VPN tunnel
or SSH port forwarding to the localhost VNC listener.

If you want a second Mac running alongside this one, give it its own disk,
service name, config directory and host ports. The setup arguments are
`-ServiceName`, `-OutputDirectory`, `-ProdPort`, `-DevPort`, `-VncPort`, and
`-QmpPort`. Inside each Mac, Public Address can still listen on 23 and 5555.

## Install the service

After you've made a call and can reach Finder over VNC, shut down the Mac
from Finder and wait for the QEMU window to close. You're about to give
the Windows service the same disk you were running on the desktop.
Open an administrator PowerShell window and run the installer.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\PublicAddressVM\Install-Service.ps1" -Enable
```

With `-Enable`, the service starts now and again when Windows boots. Leave
that switch off to install it disabled. The installer downloads and verifies
[WinSW 2.12.0](https://github.com/winsw/winsw/releases/tag/v2.12.0). It
puts its own configuration in `%ProgramFiles%\PublicAddressVM`. If you
later change the service's paths or ports, stop it first and update both
its configuration and its XML command line.

The watchdog starts **paused**. Once Prod answers a call under the service,
remove the maintenance file to let the watchdog take over.

```powershell
Remove-Item -LiteralPath "$env:ProgramData\PublicAddressVM\maintenance"
```

Once a minute the watchdog looks for QEMU and calls Prod as far as the
`USERNAME` prompt. A missing VM triggers recovery on that check. A Mac
that's running gets three minutes to boot, then three failed calls before
the watchdog restarts the service. It leaves at least three minutes between
restart attempts. Recovery restarts the whole Mac, so put the maintenance
file back whenever you take the board down on purpose. The watchdog log
and state are under `%ProgramData%\PublicAddressVM`. Substitute your
service name in these paths if you've chosen a different one.

## Deploying modules

The Mac desktop in the prepared image has **PA Module Receiver** for Dev
and **PA Prod Receiver** for Prod. Start Deploy on Windows and wait for
`Host listening on port` before you quit the board you're updating and
open its receiver. The receiver connects back to Windows, installs the
files, and quits. Keep both receivers out of Startup Items.

For a Mac you've set up yourself, transfer the two `.bin` files from
`environment/receivers/`, expand them with StuffIt Expander on the Mac, and
put the applications on the desktop. They reach Windows at `10.0.2.2` on
port 18082 for Dev or 18083 for Prod. If you use a different host or port,
generate the matching receiver with `Prepare-Guest.ps1`.
[Source and build guide](https://github.com/PublicAddressBBS/PublicAddressBBS-source/blob/main/docs/COMPILING.md)

Deploy pauses the watchdog while a local installation is underway. For a
custom service name, set `watchdogDirectory` on the corresponding build
targets to the service's runtime directory, for example
`%ProgramData%\PAReduxTest`. That way Deploy pauses the Mac you're working on.

## What's in this directory

| File | When you'll use it |
| --- | --- |
| `New-Environment.ps1` | Set up a working disk, local ports, VNC password, and optional desktop shortcut. |
| `Start-VM.ps1` | Start QEMU in a window or add `-Headless` to use VNC. |
| `Environment.ps1` | Shared settings used by the launcher and installer. |
| `Install-Service.ps1` | Install the Windows service and its scheduled watchdog task. |
| `Watch-BBS.ps1` | The script Windows runs to check on the board. |
| `receivers/*.bin` | Install the two Mac receiver applications on another guest. |
| `Verify-Release.py` | Check the expanded BBS files in a distribution checkout. |

## Guest pointer driver

The image uses [UTM's Mac OS 9.2.1 disk](https://github.com/utmapp/vm-downloads/releases/tag/mac-os-9.2.1)
with [USB Tablet INIT pre-release 5](https://github.com/kanjitalk755/macos9-usb-tablet/releases/tag/pre-release5)
installed in **System Folder > Extensions**. The launcher supplies
`-device usb-tablet` on a `mac99` machine without `via=pmu`. If the pointer
in VNC and the one on the Mac disagree about where you clicked, check both
the guest extension and the QEMU device. [Driver license](licenses/USBTabletINIT-MIT.txt)

[Running Your BBS](../running-your-bbs.md) · [Release checks](validation.md)
