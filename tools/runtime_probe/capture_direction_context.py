"""Read the complete 005C6710 dependency graph, including an explicit NULL root."""
import struct


def capture_direction_context(reader, raw):
    rows = reader.read([('direction-human-global', 0xae2c74, 4),
                        ('direction-club-count', 0xae2378, 4)])
    context = struct.unpack('<I', bytes.fromhex(rows[0]['hex']))[0]
    if context:
        rows += reader.read([('direction-human-context', context, 8)])
    fixture = struct.unpack_from('<I', raw, 0x4792)[0]
    if fixture:
        meta = reader.read([('direction-fixture-probe', fixture, 0x18)])[0]
        club = struct.unpack_from('<I', bytes.fromhex(meta['hex']), 0x14)[0]
        if club:
            rows += reader.read([('direction-fixture-club', club, 4)])
    return rows
