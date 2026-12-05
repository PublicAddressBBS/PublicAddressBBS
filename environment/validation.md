# What We Tried Before Release

We started where you will, with an empty caller list and a terminal ready
to call in. We made a new account on Prod and Dev, logged off, and called
back on both. The welcome screen and main menu came up in ANSI colour.

We installed the StuffIt download on a separate Mac OS 9 guest and made
the same first call there. The archive opens with StuffIt Expander and
gives you a fresh board ready for its first account.

On Windows we ran the Mac as a service and opened its desktop over VNC.
The setup password worked and the mouse landed where we clicked, including
after reconnecting. We also put a missing module back on Dev and sent an
update to Prod with the supplied receivers. Both boards took calls again
after deployment.

Finally, we stopped Prod and let the watchdog bring it back. Then we
stopped the whole VM and let it recover again. Both times the Mac started,
Prod opened, and our account could log back in without anyone tending the
desktop. Recovery restarts the Mac and disconnects active callers. Dev
stays down until you open it again.

We used Mac OS 9.2.1, QEMU PowerPC 11.1.0, and Windows PowerShell 5.1.
For your own setup, work up from a first call to VNC and then to automatic
recovery. [Running Your BBS](../running-your-bbs.md)
