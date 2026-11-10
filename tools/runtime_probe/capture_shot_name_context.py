"""Read goal-notice name strings at the held root, without game helper calls."""
import struct


def capture_shot_name_context(reader, raw):
    assert len(raw) >= 0x4796+40*446
    plans = []
    for index in range(40):
        token, = struct.unpack_from('<I', raw, 0x4796+index*446+0x69)
        if token:
            plans.append(('shot-name-staff-'+str(index), token, 110))
    rows = reader.read(plans)
    strings = [('shot-name-special-literal', 0xa16110, 256)]
    for row in rows:
        staff = bytes.fromhex(row['hex'])
        for offset in (4, 8, 12):
            pointer, = struct.unpack_from('<I', staff, offset)
            if pointer:
                strings.append((row['label']+'-string-'+str(offset), pointer, 256))
    for row in reader.read(strings):
        data = bytes.fromhex(row['hex'])
        end = data.find(b'\0')
        assert end >= 0, 'Shot name exceeds the declared 255-byte capture budget'
        row.update(size=end+1, hex=data[:end+1].hex())
        rows.append(row)
    assert reader.read([(r['label'], r['address'], r['size']) for r in rows]) == rows, 'Shot names changed during held reads'
    return [dict(row, module=row['label']=='shot-name-special-literal') for row in rows]
