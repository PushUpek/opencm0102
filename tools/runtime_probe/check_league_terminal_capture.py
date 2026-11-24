#!/usr/bin/env python3
"""Check held league-terminal acquisition and drift detection, not live rules."""
import struct
from capture_league_terminal_context import capture_league_terminal_context


class Reader:
    def __init__(self, *, kind=2, count=2, league=True, drift=None):
        self.drift = drift
        self.match = bytearray(65536)
        struct.pack_into('<2I', self.match, 0x478E, 0x2000, 0x3000)
        fixture = bytearray(80)
        struct.pack_into('<i', fixture, 0, 7)
        head = bytearray(0xDA)
        struct.pack_into('<h', head, 0x3E, count)
        head[0x43] = kind
        struct.pack_into('<I', head, 0xB1, 0x8000)
        self.memory = {0x10000+0x478E: bytes(self.match[0x478E:0x4796]),
                       0x3000: bytes(fixture), 0xAE23D0: struct.pack('<I', 0x20000),
                       0x20000+7*107: bytes(range(107)),
                       0xADADFC: struct.pack('<I', 0x4000),
                       0x4000+7*4: struct.pack('<I', 0x6000 if league else 0),
                       0x6000: bytes(head),
                       0x8000: struct.pack('<I', 0x9000)+bytes(55),
                       0x8000+59: bytes(59), 0x9000: bytes(range(107))}
        for i, address in enumerate((0x9CF6B0, 0x9CF5D8, 0x9CF548)):
            self.memory[address] = struct.pack('<I', 100+i)

    def read(self, plan):
        rows = [dict(label=label, address=address, size=size,
                     hex=self.memory[address][:size].hex()) for label, address, size in plan]
        if len(plan) > 1:
            for row in rows:
                if row['address'] == self.drift:
                    data = bytearray.fromhex(row['hex'])
                    data[-1] ^= 1
                    row['hex'] = data.hex()
        return rows


def main():
    entry = dict(match=0x10000)
    checks = 0
    baseline = None
    for options, expected in (({}, 13), ({'kind': 1}, 10), ({'count': 0}, 10), ({'league': False}, 9)):
        reader = Reader(**options)
        rows = capture_league_terminal_context(reader, entry, reader.match)
        assert len(rows) == expected
        if not options:
            baseline = rows
            club, = [row for row in rows if row['label'] == 'league-terminal-first-club']
            assert bytes.fromhex(club['hex'])[0x57:0x64] == bytes(range(0x57, 0x64))
            league, = [row for row in rows if row['label'] == 'league-terminal-league']
            assert league['size'] == 0xDA
        checks += 1
    for row in baseline:
        reader = Reader(drift=row['address'])
        try:
            capture_league_terminal_context(reader, entry, reader.match)
        except AssertionError as error:
            assert 'changed during held read' in str(error)
        else:
            raise AssertionError('Undetected drift '+row['label'])
        checks += 1
    for count in (-1, 513):
        reader = Reader(count=count)
        try:
            capture_league_terminal_context(reader, entry, reader.match)
        except AssertionError as error:
            assert 'outside capture budget' in str(error)
        else:
            raise AssertionError('Unbounded league count accepted')
        checks += 1
    print(f'league terminal capture checks={checks} mismatches=0 (synthetic acquisition only)')


if __name__ == '__main__':
    main()
