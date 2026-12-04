# Public Address Redux v1.1

Curious what's in the download? Browse the application, modules, transfer
protocols, and the screens your callers will see on a fresh board.

When you're ready to install, open the StuffIt download inside Mac OS 9.
StuffIt puts the Mac files back together for you, including the parts Finder
needs to run them. [Public Address Redux v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1)

## Reading this directory

`files/` holds each file's ordinary data fork. Its `._` companion is an
[AppleDouble](https://www.rfc-editor.org/rfc/rfc1740.html) file containing the
resource fork and Finder information. Keep both. A zero-byte data file can
still be a complete executable module: its code lives in the resource fork.

`manifest.json` records original Mac names, directory entries, Finder metadata,
fork sizes and SHA-256 hashes. Names that Windows cannot represent are escaped
as `%HH`; for example, the classic invisible icon file is stored as `Icon%0D`.
Empty directories are listed in the manifest because Git does not store them.

With Python 3 installed, verify the checked-out tree from the repository root:

```powershell
python .\environment\Verify-Release.py
```

Your first caller gets a clean board with empty mail and a call counter at
zero. The setup guide takes you from there. [Running Your BBS](../running-your-bbs.md)
