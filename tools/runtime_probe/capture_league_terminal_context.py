"""Raw held inputs for004B0700 and bounded006854A0 league FT guards.

Collect before the first root. A later read cannot repair an earlier capture.
No helper eligibility/standing result is computed or exported here.
"""
import struct


def capture_league_terminal_context(reader, entry, raw_match):
    assert len(raw_match) == 65536
    u32 = lambda data, at=0: struct.unpack_from('<I', data, at)[0]
    rows = []

    def read(label, address, size):
        assert 0 < address < 0x80000000 and 0 < size <= 4096
        row, = reader.read([('league-terminal-'+label, address, size)])
        assert (row['address'], row['size']) == (address, size)
        data = bytes.fromhex(row['hex'])
        assert len(data) == size
        rows.append(row)
        return data

    pointers = read('match-pointers', entry['match']+0x478E, 8)
    assert pointers == raw_match[0x478E:0x4796]
    fixture = read('fixture', u32(raw_match, 0x4792), 80)
    index = struct.unpack_from('<i', fixture)[0]
    assert 0 <= index < 65536, 'ordinary fixture index outside capture budget'
    competitions = u32(read('competition-root', 0xAE23D0, 4))
    read('competition', competitions+index*107, 107)
    for address in (0x9CF6B0, 0x9CF5D8, 0x9CF548):
        read(f'special-id-{address:08x}', address, 4)
    table = u32(read('league-root', 0xADADFC, 4))
    league = u32(read('league-slot', table+index*4, 4))
    if league:
        # Includes +A9 and +D9 used by006854A0's early gates.
        head = read('league', league, 0xDA)
        count = struct.unpack_from('<h', head, 0x3E)[0]
        assert 0 <= count <= 512, 'league members outside capture budget'
        members = u32(head, 0xB1)
        if head[0x43] == 2 and count and members:
            for index in range(count):
                member = read(f'member-{index}', members+index*59, 59)
                if index == 0:
                    #004B0700 compares this club's +57/+60 with league+4.
                    read('first-club', u32(member), 0x6B)
    repeated = reader.read([(r['label'], r['address'], r['size']) for r in rows])
    assert repeated == rows, 'league terminal context changed during held read'
    return rows
