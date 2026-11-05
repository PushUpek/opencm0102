"""Bounded raw dependencies of restart rating; no captured helper answers.

Conditional international eligibility/date lookups and later competition tables
are outside this collector's contract and must remain port boundaries if reached.
"""
import struct


def capture_restart_context(reader, raw):
    assert len(raw) == 65536
    u32 = lambda data, at: struct.unpack_from('<I', data, at)[0]
    rows = reader.read([('restart-seed', 0xdd7120, 4),
                        ('restart-staff-limit', 0xae2364, 4)] +
                       [('restart-nation-id-' + hex(address), address, 4) for address in
                        [0x9cf2e4, 0x9cf45c, 0x9cf510, 0x9cf3e4, 0x9cf2dc,
                         0x9cf224, 0x9cf3f4, 0x9cf360, 0x9cf4f0, 0x9cf434]])
    staff, clubs, details, nations = set(), set(), set(), set()
    captured_staff, captured_clubs = {}, {}
    for side in range(2):
        team = 0x9032 + side * 0xd0
        assert u32(raw, team + 0x12), 'Missing match back-pointer'
        staff.add(u32(raw, team + 0x1b))
        details.add(u32(raw, team + 0x1f))
        clubs.update([u32(raw, team + 0x2f), u32(raw, team + 0x33)])
    staff.update(u32(raw, 0x4796 + j * 446 + 0x69) for j in range(40))
    # Follow club owner/coach references, including aliases and cycles, once.
    for _ in range(8):
        pending_staff = sorted(staff - {0} - captured_staff.keys())
        pending_clubs = sorted(clubs - {0} - captured_clubs.keys())
        assert len(staff) <= 96 and len(clubs) <= 48, 'Restart graph exceeds capture budget'
        if not pending_staff and not pending_clubs:
            break
        batch = reader.read([('restart-staff-' + hex(address), address, 110) for address in pending_staff] +
                            [('restart-club-' + hex(address), address, 0xd3) for address in pending_clubs])
        rows += batch
        for row in batch:
            data = bytes.fromhex(row['hex'])
            if row['label'].startswith('restart-staff-'):
                captured_staff[row['address']] = data
                clubs.add(u32(data, 0x39))
                nations.update([u32(data, 0x1a), u32(data, 0x1e)])
                details.add(u32(data, 0x69))
            else:
                captured_clubs[row['address']] = data
                staff.add(u32(data, 0xcf))
                nations.add(u32(data, 0x53))
    else:
        raise AssertionError('Restart graph depth exceeds capture budget')
    info = {u32(data, 0x61) for data in captured_staff.values()} - {0}
    rows += reader.read([('restart-info-' + hex(address), address, 64) for address in sorted(info)] +
                        [('restart-manager-' + hex(address), address, 34) for address in sorted(details - {0})] +
                        [('restart-nation-' + hex(address), address, 4) for address in sorted(nations - {0})])
    assert reader.read([(r['label'], r['address'], r['size']) for r in rows]) == rows, \
        'Restart dependencies changed during traversal'
    return rows


def capture_restart_calendar_context(reader):
    """Raw 005FD210/005FD480 rows, including flags and calendar state; no answers."""
    rows = reader.read([('restart-calendar-root', 0xb63c98, 4)])
    root = struct.unpack('<I', bytes.fromhex(rows[0]['hex']))[0]
    assert root, 'Missing restart calendar root'
    header = reader.read([('restart-calendar-header', root, 8)])
    rows += header
    base, count = struct.unpack('<Ii', bytes.fromhex(header[0]['hex']))
    assert 0 <= count <= 32 and (count == 0 or base), 'Invalid restart calendar extent'
    rows += reader.read([('restart-calendar-row-' + str(i), base + i * 0xa6ef + 0x9a01, 0xd1)
                         for i in range(count)])
    assert reader.read([(r['label'], r['address'], r['size']) for r in rows]) == rows, \
        'Restart calendar changed during traversal'
    rows[0] = dict(rows[0], module=True)
    return rows
