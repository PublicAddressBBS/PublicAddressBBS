# Inside the StuffIt archive

This is the expanded Public Address Redux distribution. If you'd like to
know what a caller sees at login, start with `files/Files/ASCII Welcome`.
The board reads that text from disk, so you can give callers a different
greeting without writing a line of Pascal. Its colour counterpart is
`ANSI Welcome` in the same folder.

To install the board, open the StuffIt download inside Mac OS 9. StuffIt
puts the application, its modules, and the files they expect back together
with their Mac names and icons. [Public Address Redux v1.1](https://github.com/PublicAddressBBS/PublicAddressBBS/releases/tag/redux-v1.1)

## Reading this directory

A module may look empty when you browse it here. That's normal for a
classic Mac file whose code lives in its resource fork. The ordinary file
in `files/` holds the data fork, and its `._` companion holds the resource
fork and Finder information in AppleDouble format. Keep the pair together
when copying this checkout.

`manifest.json` lists the original Mac names, empty directories, Finder
information and checksums. A name such as `Icon%0D` is how we represent a
Mac filename that contains a carriage return on Windows. With Python 3
installed, you can check your checkout from the repository root.

```powershell
python .\environment\Verify-Release.py
```

[Installation and first call](../running-your-bbs.md#installation)
