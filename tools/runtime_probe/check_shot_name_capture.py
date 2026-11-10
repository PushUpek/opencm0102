#!/usr/bin/env python3
"""Controlled name graph, null pointers, byte preservation and held-read guards."""
import struct
from capture_shot_name_context import capture_shot_name_context


class Reader:
    def __init__(self, unterminated=False, changed=False):
        self.memory = {}; self.changed = changed; self.calls = 0
        staff = bytearray(110)
        struct.pack_into('<3I', staff, 4, 0x20000, 0x21000, 0)
        for address, data in [(0x10000, staff), (0x20000, b'Roland\0'),
                              (0x21000, b'Gr\xf6th\0'), (0xa16110, b'Special\0')]:
            for i, value in enumerate(bytes(data).ljust(256, b'x')):
                self.memory[address+i] = value
        if unterminated:
            for i in range(256): self.memory[0x21000+i] = 65

    def read(self, plans):
        self.calls += 1
        rows = []
        for label, address, size in plans:
            data = bytes(self.memory[address+i] for i in range(size))
            if self.changed and self.calls == 3 and label.endswith('string-8'):
                data = bytes([data[0]^1])+data[1:]
            rows.append(dict(label=label,address=address,size=size,hex=data.hex()))
        return rows


def main():
    raw = bytearray(65536)
    struct.pack_into('<I', raw, 0x4796+0x69, 0x10000)
    rows = capture_shot_name_context(Reader(), raw)
    assert len(rows)==4 and sum(row['module'] for row in rows)==1
    name = next(row for row in rows if row['label'].endswith('string-8'))
    assert bytes.fromhex(name['hex']) == b'Gr\xf6th\0' and name['size']==6
    empty = capture_shot_name_context(Reader(), bytes(65536))
    assert len(empty)==1 and empty[0]['module']
    for reader in (Reader(unterminated=True), Reader(changed=True)):
        try: capture_shot_name_context(reader, raw)
        except AssertionError: pass
        else: raise AssertionError('Missing name-budget/stability rejection')
    print('shot_name_capture controlled_checks=4 mismatches=0')


if __name__=='__main__': main()
