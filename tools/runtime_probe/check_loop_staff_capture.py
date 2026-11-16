#!/usr/bin/env python3
"""Check staff pointer collection without interpreting player scalar bytes as pointers."""
import struct
from pathlib import Path
from types import SimpleNamespace
from capture_loop_input import collect_loop_input


class Reader:
    def __init__(self, missing_staff=False):
        self.memory = {}; self.requests = []
        raw = bytearray(65536)
        struct.pack_into('<I', raw, 0x4792, 0x50000)
        struct.pack_into('<2I', raw, 0xf56e, 0x60000, 0x61000)
        # Pointer-shaped counters must never trigger external reads.
        for offset in (0x1a, 0x1e, 0x39):
            struct.pack_into('<I', raw, 0x4796+offset, 0x76540000+offset)
        staff = bytearray(110)
        struct.pack_into('<I', staff, 0x39, 0x71000)
        struct.pack_into('<2I', staff, 0x1a, 0x72000, 0x72000)
        if not missing_staff:
            struct.pack_into('<I', raw, 0x4796+0x69, 0x70000)
        for address, data in [(0x100000, raw), (0x50000, bytes(80)),
                              (0x60000, bytes(2376)), (0x61000, bytes(2376)),
                              (0x70000, staff), (0x71000, bytes(87)),
                              (0x72000, b'ABCD'), (0xae23bc, struct.pack('<I',0x70000)),
                              (0xb67c30-406, bytes(814))]:
            for i, value in enumerate(data): self.memory[address+i] = value

    def read(self, plans):
        result = []
        for label, address, size in plans:
            self.requests.append((label, address, size))
            data = bytes(self.memory[address+i] for i in range(size))
            result.append(dict(label=label,address=address,size=size,hex=data.hex()))
        return result


def main():
    args = SimpleNamespace(until='offball',recovery=False,commentary=False,choice=False)
    for missing in (False, True):
        reader = Reader(missing)
        captured = collect_loop_input(reader,dict(match=0x100000),args,None,None,Path('/tmp/unused-staff-check'))
        external = [r for r in captured['records'] if r['label'].startswith('player-')]
        assert not any(0x76540000 <= address < 0x76540100 for _,address,_ in reader.requests)
        if missing:
            assert not external
        else:
            assert [(r['label'],r['address'],r['size']) for r in external] == [
                ('player-club-0',0x71000,87),('player-nation-0',0x72000,4)]
            assert bytes.fromhex(external[1]['hex']) == b'ABCD'
    print('loop_staff_capture controlled_checks=5 mismatches=0')


if __name__ == '__main__': main()
