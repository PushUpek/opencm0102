#!/usr/bin/env python3
"""Check held graph acquisition, including corruption and reread detection."""
import struct
from capture_publication_context import capture_publication_context


class Reader:
    def __init__(self, count=2, corruption=None):
        self.corruption = corruption
        self.reads = 0
        self.match = bytearray(65536)
        struct.pack_into('<2I', self.match, 0x478E, 0x2000, 0x3000)
        self.memory = {0xB67DC8: struct.pack('<I', 1), 0x10000+0x478E: bytes(self.match[0x478E:0x4796]),
                       0x2000: struct.pack('<hIII',count,0x4000 if count else 0,0x4100 if count else 0,0),
                       0x3000: bytes(80),
                       0x4000: struct.pack('<IHII',0x5000,25,0x4100,0),
                       0x4100: struct.pack('<IHII',0x5100,25,0,0x4000),
                       0x5000: bytes(range(25)),0x5100: bytes(range(24,-1,-1))}
        if corruption == 'cycle':
            self.memory[0x4100] = struct.pack('<IHII',0x5100,25,0x4000,0x4000)
        if corruption == 'back':
            self.memory[0x4100] = struct.pack('<IHII',0x5100,25,0,0x9999)
        if corruption == 'payload':
            self.memory[0x4100] = struct.pack('<IHII',0x5000,25,0,0x4000)
        if corruption == 'size':
            self.memory[0x4000] = struct.pack('<IHII',0x5000,5000,0x4100,0)

    def read(self, plan):
        self.reads += 1
        rows = [dict(label=name,address=address,size=size,hex=self.memory[address][:size].hex()) for name,address,size in plan]
        if self.corruption == 'drift' and self.reads > 1 and any(r['label']=='publication-switch' for r in rows):
            rows[0]['hex'] = '00000000'
        return rows


def main():
    for count in (0,2):
        reader=Reader(count)
        rows=capture_publication_context(reader,dict(match=0x10000),reader.match)
        assert len(rows)==4+count*2
    for fault in ('cycle','back','payload','size','drift'):
        reader=Reader(corruption=fault)
        try:
            capture_publication_context(reader,dict(match=0x10000),reader.match)
        except AssertionError:
            pass
        else:
            raise AssertionError('Undetected '+fault)
    print('publication capture checks=7 mismatches=0')


if __name__ == '__main__':
    main()
