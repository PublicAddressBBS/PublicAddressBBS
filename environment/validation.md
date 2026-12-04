# Redux v1.1 release checks

Release checks were run on disposable copies of the clean disk on 4 December
2026. The frozen template was never used for test accounts or deployments.
The working BBS installation was not part of these tests.

## Installation and packaging

- Both clean installations contain 62 module files from the standard build
  and the branded host. All 124 installed module copies and both host copies
  were compared with their build packages, including resource forks.
- Prod listens on guest socket 23; Dev uses 5555. The template contains no BBS
  users, mail, logs or call history, and its system passwords are unset.
- Only Prod has a Startup Items alias. Both deployment receivers are manual.
- Native DropStuff 6 created the StuffIt archive. A separate guest downloaded
  the Windows copy and expanded it with native StuffIt Expander after its
  existing BBS installations had been removed.
- All 120 extracted data forks and resource forks matched the packaged files
  byte for byte. File names, types, creators and Finder metadata matched,
  apart from the native initialization flags `kHasBeenInited` and
  `kExtendedFlagsAreInvalid`. No other metadata differences were ignored.
- The expanded Git tree passed `Verify-Release.py`, including every data fork,
  AppleDouble resource fork, Finder record and original Mac filename.
- The independently extracted StuffIt installation then accepted its first
  caller as user 1. Full registration and a separate subsequent login passed,
  with ANSI output, the Redux welcome, main menu and logout.

## Caller and deployment checks

- Prod and Dev each accepted their first Telnet registration as user 1.
  Registration, password verification, feedback cancellation, main menu and
  logout passed. Separate subsequent logins passed, including ANSI colour
  and the updated welcome text.
- The normal build/deploy engine detected a deliberately missing Dev module
  and installed it through the native receiver. A selected Prod redeployment
  also completed through its own receiver. Installed fork comparisons and
  subsequent logins passed for both installations.
- The actual SYSTEM watchdog stayed paused while the deployment listener held
  its exclusive maintenance lock, with the manual pause marker absent.
- Ten build/deploy protocol tests covered inventory, repeat deployment,
  acknowledgements, failures and release of the maintenance lock.

## Windows and remote console

- Portable setup passed under Windows PowerShell 5.1, including absolute paths,
  comma escaping, distinct ports, Prod-only external binding, protected local
  credentials and refusal to replace an existing configuration.
- The installer created and started a separate Automatic Windows service and
  a SYSTEM scheduled watchdog task. Test ports and disks were isolated.
- VNC accepted the generated password and rejected an incorrect password.
  Actual RFB pointer events selected separated screen positions correctly,
  including after reconnecting. USB Tablet INIT supplies absolute positioning.
- With Prod stopped, the scheduled watchdog recorded three consecutive failed
  checks, restarted the service, and returned to Healthy. The guest passed
  through startup without a Disk First Aid prompt, Prod opened automatically,
  and the existing caller logged in and out successfully. No manual restart
  or dialog dismissal was used.
- After the cooldown expired, QEMU was stopped through QMP without shutting
  down Mac OS 9. The next scheduled check detected the absent VM and restarted
  its service. Prod again started unattended and passed an existing-account
  login. A connection attempted during boot disconnected; after startup the
  login passed and the watchdog returned to Healthy.

## Tested configuration

Mac OS 9.2.1, QEMU PowerPC 11.1.0 (`v11.1.0-12130-ge470268ff4`), `mac99`,
512 MB RAM, TCG, USB tablet, and QEMU user networking. The guest uses
USB Tablet INIT pre-release 5. Windows service supervision uses pinned
WinSW 2.12.0; setup verifies its SHA-256 before installation.

These checks cover release installation, packaging, deployment and recovery.
They do not rerun every module's restoration test suite. Module implementation
and comparison records belong to the source project. Dev remains a manually
started board; watchdog recovery restarts the whole guest and interrupts its
callers. Automatic disk checks are disabled in the prepared image.
