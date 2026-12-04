"""Verify the expanded release's data forks and AppleDouble metadata (Python3).

Run from any directory: python environment/Verify-Release.py
The SIT remains the installation artifact; this checks the browseable Git copy.
"""
import argparse
import hashlib
import json
import struct
from pathlib import Path


def digest(data):
    return hashlib.sha256(data).hexdigest()


def require(condition,message):
    if not condition:
        raise ValueError(message)


def verify(release):
    manifest=json.loads((release/'manifest.json').read_text(encoding='utf8'))
    tree=(release/'files').resolve()
    count=0
    expected=set()
    for row in manifest['entries']:
        target=(tree/row['storedPath']).resolve()
        if target!=tree and tree not in target.parents:
            raise ValueError('Manifest path leaves release tree')
        if row['kind']=='directory':
            continue  # Git does not store empty directories; manifest does.
        data=target.read_bytes()
        sidecar_path=target.with_name('._'+target.name)
        expected.update((target,sidecar_path))
        sidecar=sidecar_path.read_bytes()
        require(digest(data)==row['dataSHA256'],f'Data fork mismatch: {target}')
        require(digest(sidecar)==row['appleDoubleSHA256'],f'Metadata mismatch: {target}')
        magic,version,_,size=struct.unpack_from('>II16sH',sidecar)
        require((magic,version)==(0x51607,0x20000),'Invalid AppleDouble header')
        entries={}
        for i in range(size):
            kind,offset,length=struct.unpack_from('>III',sidecar,26+12*i)
            require(offset>=26+12*size and offset+length<=len(sidecar),'Invalid AppleDouble entry')
            require(kind not in entries,'Duplicate AppleDouble entry')
            entries[kind]=sidecar[offset:offset+length]
        require(digest(entries[2])==row['resourceSHA256'],f'Resource fork mismatch: {target}')
        require(entries[9].hex()==row['finderInfo'],f'Finder metadata mismatch: {target}')
        require(entries[3].decode('mac_roman')==row['path'][-1],'Original filename mismatch')
        require(len(data)==row['dataBytes'] and len(entries[2])==row['resourceBytes'],'Fork size mismatch')
        count+=1
    require(expected=={p.resolve() for p in tree.rglob('*') if p.is_file()},'Unexpected or missing files in expanded tree')
    return count


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('release',nargs='?',type=Path,default=Path(__file__).resolve().parents[1]/'release')
    args=parser.parse_args()
    print(f'PASS: {verify(args.release)} files, both forks and Finder metadata match the release manifest.')
