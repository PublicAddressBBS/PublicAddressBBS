# Public Address Redux v1.1

This is the expanded copy of `publicAddress-redux-v1.1.sit`: 120 Mac files,
including the application, 62 restored module files, protocols and clean
defaults. The application displays **Public Address** and **(2026) v1.1**.
Original credits remain, with **Redux by: Limping Ninja** added to the splash.

For installation, download the StuffIt archive from the BBS release and expand
it inside Mac OS 9. Follow [Running Your BBS](../running-your-bbs.md) to put
copies in Prod and Dev and set their ports.

## Reading this directory

`files/` holds each file's ordinary data fork. Its `._` companion is an
[AppleDouble](https://www.rfc-editor.org/rfc/rfc1740.html) file containing the
resource fork and Finder information. Keep both. A zero-byte data file can
still be a complete executable module: its code lives in the resource fork.

`manifest.json` records original Mac names, directory entries, Finder metadata,
fork sizes and SHA-256 hashes. Names that Windows cannot represent are escaped
as `%HH`; for example, the classic invisible icon file is stored as `Icon%0D`.
Empty directories are listed in the manifest because Git does not store them.

This tree is for browsing and verification. Copying only its ordinary files
into a Mac folder discards required metadata. Use the `.sit` for installation.

With Python 3 installed, verify the checked-out tree from the repository root:

```powershell
python .\environment\Verify-Release.py
```

The archive was created with native DropStuff 6 and extracted independently
with StuffIt Expander. All 120 data forks and resource forks matched byte for
byte. Finder type, creator and metadata matched apart from the initialization
flags set by the native import. No caller accounts, mail or logs are included;
system passwords are unset and the call counter starts at zero.

The Pascal source and single build engine are in
[PublicAddressBBS-source](https://github.com/PublicAddressBBS/PublicAddressBBS-source).
