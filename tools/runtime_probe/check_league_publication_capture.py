#!/usr/bin/env python3
"""Exercise raw league globals and reject drift at every new address."""
import json
import struct
import tempfile
from pathlib import Path
from capture_publication_context import (LEAGUE_PUBLICATION_GLOBALS,
                                         capture_publication_context,
                                         write_publication_context)
from check_publication_capture import Reader


class LeagueReader(Reader):
    def __init__(self, count=2, drift=None):
        super().__init__(count=count)
        self.drift = drift
        for i, address in enumerate(LEAGUE_PUBLICATION_GLOBALS):
            # Deliberately non-NULL opaque B74318. No graph may be read through it.
            self.memory[address] = struct.pack('<I', 0xDEADBEEF if i == 0 else i*97)

    def read(self, plan):
        rows = super().read(plan)
        if self.reads > 1:
            for row in rows:
                if row['address'] == self.drift:
                    row['hex'] = '00000000'
        return rows


def main():
    checks = 0
    entry = dict(match=0x10000)
    for count in (0, 2):
        reader = LeagueReader(count)
        rows = capture_publication_context(reader, entry, reader.match, league=True)
        assert len(rows) == 14+count*2
        for address in LEAGUE_PUBLICATION_GLOBALS:
            row, = [r for r in rows if r['address'] == address]
            assert row['size'] == 4 and bytes.fromhex(row['hex']) == reader.memory[address]
        checks += 1
    for address in LEAGUE_PUBLICATION_GLOBALS:
        reader = LeagueReader(drift=address)
        try:
            capture_publication_context(reader, entry, reader.match, league=True)
        except AssertionError as error:
            assert 'changed during held read' in str(error)
        else:
            raise AssertionError(f'Undetected league global drift {address:08x}')
        checks += 1
    with tempfile.TemporaryDirectory() as directory:
        prefix = Path(directory)/'capture'
        for stage, league in (('input', False), ('output', True)):
            reader = LeagueReader()
            result = write_publication_context(reader, entry, prefix, stage, reader.match, league=league)
            packet = json.loads((prefix.parent/result['file']).read_text())
            assert packet['kind'] == f'raw-final-publication-context-v{2 if league else 1}'
            assert packet['reread_equal'] and result['records'] == (18 if league else 8)
            checks += 1
    print(f'league publication capture checks={checks} mismatches=0 (synthetic acquisition only)')


if __name__ == '__main__':
    main()
