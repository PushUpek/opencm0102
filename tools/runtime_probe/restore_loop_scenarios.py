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
    with zipfile.ZipFile(archive) as z:
        assert set(z.namelist()) == set(manifest['entries_sha256'])
        # Read and verify every member before writing any member.
        data = {}
        for name, expected in manifest['entries_sha256'].items():
            assert PathName(name), name
            raw = z.read(name)
            assert sha(raw) == expected, name
            path = destination/name
            assert not path.is_symlink(), name
            if path.exists():
                assert path.read_bytes() == raw, f'Preserve differing local file: {path}'
            data[name] = raw
        for name, raw in data.items():
            (destination/name).write_bytes(raw)
    for label in manifest['labels']:
        assert PathName(label) and label.replace('-', '').isalnum()
        path = destination/(label+'.table.bin')
        assert not path.is_symlink()
        if path.exists():
            assert path.read_bytes() == data['random-table.bin']
        path.write_bytes(data['random-table.bin'])
        if label+'.output.json' in data:
            subprocess.run([sys.executable,str(ROOT/'tools/runtime_probe/prepare_loop_entry_replay.py'),label],cwd=ROOT,check=True)
    print(f"Restored and verified {len(data)} raw files; {len(manifest['labels'])} scenario labels")


def PathName(name):
    return name not in ('.','..') and '/' not in name and '\\' not in name and ':' not in name


def main():
    restore_manifest('loop-entry-2026-10-26.json')
    restore_manifest('loop-cycle-2026-10-27.json')
    restore_manifest('loop-action-2026-10-27.json')
    restore_manifest('loop-selector-2026-10-27.json')
    restore_manifest('loop-commentary-2026-10-27.json')


if __name__ == '__main__':
    main()
