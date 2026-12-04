# Public Address Environment

This directory is the planned home for the files that run and maintain a
Public Address guest. The operating guide is [Running Your BBS](../running-your-bbs.md).

The prepared QEMU image will be attached to a separate environment release.
It does not belong in this directory or in Git history. The BBS release will
carry `publicAddress-redux-v1.1.sit` as its own attachment.

## Component Inventory

| Component | Purpose | Current location/status |
|-----------|---------|-------------------------|
| Desktop launcher | Start the working guest with a visible QEMU window | Tested local setup; portable packaging pending |
| WinSW service configuration and installer | Run QEMU as `PublicAddressVM`, automatically and headless | Tested local setup; paths must be parameterized before distribution |
| `Watch-BBS.ps1` | Check QEMU and Prod; recover after process failure or three failed BBS checks | Tested locally under `.pa-local/vm-startup`; not yet packaged here |
| `Install-Watchdog.ps1` | Install the protected script and SYSTEM scheduled task | Local installer; depends on the existing service and staged configuration |
| Receiver source | Guest deployment checks, transfer, backups and acknowledgements | `cross-build/guest/PA Module Receiver.applescript` in the development repository |
| Receiver setup generator | Generate matching Dev and Prod sources and optional setup web page | `cross-build/Prepare-Guest.ps1` in the development repository |
| Saved receiver applications | Ready-to-launch Dev and Prod guest applications | To be included in the clean guest; launch manually, never at startup |
| VNC configuration | Private guest console with a per-installation password | Tested with QEMU VNC and Remote Desktop Manager; portable setup pending |
| USB Tablet INIT | Match the guest pointer to the VNC pointer | Tested pre-release 5; include provenance and installation instructions when packaged |

This inventory does not mean the installers have already been shipped. The
current implementation works on the reference Windows machine. The next
packaging step is to remove personal paths and secrets, expose installation
settings, and verify installation on a clean Windows setup.

## Settings the Environment Must Carry

- QEMU executable, working directory and working disk image path.
- Prod forwarding: Windows 2323 to guest 23; Dev forwarding: Windows 5555 to guest 5555.
- Private VNC 5901 and QMP 49179 listeners.
- A locally generated VNC password, excluded from downloads and Git.
- Service startup and watchdog maintenance controls.
- Prod Startup Items alias; Dev and receivers remain manual.
- The documented automatic disk-check policy for unattended recovery.

The guest layout is `Desktop:PublicAddress:Prod:` and
`Desktop:PublicAddress:Dev:`. A clean template must contain no existing caller
accounts, private mail, site passwords or personal logs. Fresh-account setup
and empty message-base behavior must be tested before publishing it.

## Release Preparation

1. Build a fresh working guest and install the maintained Redux application and modules.
2. Create separate Prod and Dev installations, configure their ports and add the receivers.
3. Set up Prod startup, the tablet extension and the chosen disk-check policy.
4. Verify terminal login, VNC, deployment and both watchdog recovery cases.
5. Package the fork-preserving BBS tree as `publicAddress-redux-v1.1.sit`, copy
   it to Windows and verify the copied archive before removing its temporary
   guest copy. Keep the installed BBS folders.
6. Populate `release/` with a documented, fork-preserving expanded representation
   of that same archive. Record checksums and test extraction on a clean guest.
7. Publish the BBS archive with the BBS release. Publish the prepared QEMU image
   through a separate environment release identifying the compatible BBS version.

These are preparation steps for the forthcoming release. Creating this guide
does not modify the running guest, build a new image, or publish either archive.
