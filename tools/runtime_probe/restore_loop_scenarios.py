#!/usr/bin/env python3
"""Verify and restore the committed raw loop scenarios into build/."""
import hashlib
import json
import subprocess
import sys
import zipfile
from run import ROOT


def sha(data):
    return hashlib.sha256(data).hexdigest()


def restore_manifest(name):
    fixture_dir = ROOT/'research/fixtures'
    manifest = json.loads((fixture_dir/name).read_text())
    archive = fixture_dir/manifest['archive']
    assert archive.parent == fixture_dir and sha(archive.read_bytes()) == manifest['archive_sha256']
    assert sha((ROOT/'game/cm0102.exe').read_bytes()) == manifest['target_sha256']
    destination = ROOT/'build'
    destination.mkdir(exist_ok=True)
    hashes = manifest['entries_sha256']
    aliases = manifest.get('archive_aliases', {})
    assert aliases.keys() <= hashes.keys()
    for name, source in aliases.items():
        assert source in hashes and source not in aliases and hashes[name] == hashes[source]
    with zipfile.ZipFile(archive) as z:
        assert set(z.namelist()) == hashes.keys() - aliases.keys()
        # Read and verify every member before writing any member.
        data = {}
        for name, expected in hashes.items():
            if name in aliases:
                continue
            assert PathName(name), name
            raw = z.read(name)
            assert sha(raw) == expected, name
            data[name] = raw
        for name, source in aliases.items():
            assert PathName(name), name
            data[name] = data[source]
        for name, raw in data.items():
            path = destination/name
            assert not path.is_symlink(), name
            if path.exists():
                assert path.read_bytes() == raw, f'Preserve differing local file: {path}'
        for name, raw in data.items():
            (destination/name).write_bytes(raw)
    for label in manifest.get('labels', []):
        assert PathName(label) and label.replace('-', '').isalnum()
        path = destination/(label+'.table.bin')
        assert not path.is_symlink()
        if path.exists():
            assert path.read_bytes() == data['random-table.bin']
        path.write_bytes(data['random-table.bin'])
        if label+'.output.json' in data:
            subprocess.run([sys.executable,str(ROOT/'tools/runtime_probe/prepare_loop_entry_replay.py'),label],cwd=ROOT,check=True)
    print(f"Restored and verified {len(data)} raw files; {len(manifest.get('labels', []))} scenario labels")


def PathName(name):
    return name not in ('.','..') and '/' not in name and '\\' not in name and ':' not in name


def main():
    restore_manifest('loop-entry-2026-10-26.json')
    restore_manifest('loop-cycle-2026-10-27.json')
    restore_manifest('loop-action-2026-10-27.json')
    restore_manifest('loop-selector-2026-10-27.json')
    restore_manifest('loop-commentary-2026-10-27.json')
    restore_manifest('player-rating-2026-10-28.json')
    restore_manifest('player-relation-2026-10-29.json')


if __name__ == '__main__':
    main()
