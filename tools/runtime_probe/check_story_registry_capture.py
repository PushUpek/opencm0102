#!/usr/bin/env python3
"""Controlled raw story pages, null roots, budgets and held-read stability."""
import hashlib
import json
import struct
import tempfile
from pathlib import Path
from capture_story_registry_context import capture_story_registry_context, write_story_registry_context


class Reader:
    def __init__(self, count=179, manager=0x10000, table=0x20000, changed=False):
        self.calls = 0; self.changed = changed; self.memory = {}
        self.table = bytes((j*37+11)%256 for j in range(23*max(0,min(count,179))))
        for at, raw in [(0xb6b7c8,struct.pack('<I',manager)),
                        (manager,struct.pack('<IIi',table,0,count)),(table,self.table)]:
            for j, value in enumerate(raw): self.memory[at+j] = value

    def read(self, plan):
        self.calls += 1; rows = []
        for label, address, size in plan:
            raw = bytes(self.memory[address+j] for j in range(size))
            if self.changed and self.calls==4 and label=='story-registry-manager':
                raw = raw[:-1]+bytes([raw[-1]^1])
            rows.append(dict(label=label,address=address,size=size,hex=raw.hex()))
        return rows


def main():
    assert capture_story_registry_context(Reader(manager=0))['count']==0
    empty = capture_story_registry_context(Reader(count=0,table=0))
    assert len(empty['records'])==2 and empty['count']==0
    reader = Reader(); result = capture_story_registry_context(reader)
    pages = result['records'][2:]
    assert [r['size'] for r in pages]==[4096,21]
    assert b''.join(bytes.fromhex(r['hex']) for r in pages)==reader.table
    for reader in (Reader(count=-1),Reader(count=1000001),Reader(table=0),Reader(changed=True)):
        try: capture_story_registry_context(reader)
        except AssertionError: pass
        else: raise AssertionError('Missing budget/span/stability rejection')
    with tempfile.TemporaryDirectory(prefix='story-registry-check-') as folder:
        prefix = Path(folder)/'held'
        first = write_story_registry_context(Reader(),dict(match=42),prefix,'input')
        last = write_story_registry_context(Reader(count=0),dict(match=42),prefix,'output')
        assert first['file']!=last['file'] and first['count']==179 and last['count']==0
        for packet in (first,last):
            path = prefix.parent/packet['file']
            assert hashlib.sha256(path.read_bytes()).hexdigest()==packet['sha256']
            assert json.loads(path.read_text())['count']==packet['count']
        try: write_story_registry_context(Reader(),dict(match=42),prefix,'input')
        except FileExistsError: pass
        else: raise AssertionError('Existing entry packet overwritten')
    print('story_registry_capture controlled_checks=9 mismatches=0')


if __name__=='__main__':main()
