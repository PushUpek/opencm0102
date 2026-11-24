"""Raw inputs to the restart's staff-name comparison; never call a game helper."""
import struct


def capture_restart_name_context(reader, raw):
    u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
    rows=reader.read([('restart-name-session-root',0xb63c98,4),
                      ('restart-name-current-human',0xb77c7a,2),
                      ('restart-name-staff-count',0xae2364,4)])
    module_labels={r['label'] for r in rows}
    coaches=[u32(raw,0x904d+side*0xd0) for side in range(2)]
    coach_rows=reader.read([('restart-name-coach-'+str(side),token,110)
                            for side,token in enumerate(coaches) if token])
    rows+=coach_rows
    plans=[]
    for coach in coach_rows:
        data=bytes.fromhex(coach['hex'])
        for offset in (4,8,12):
            pointer=u32(data,offset)
            if pointer:
                plans.append((coach['label']+'-string-'+str(offset),pointer,256))
    for row in reader.read(plans):
        data=bytes.fromhex(row['hex']);end=data.find(b'\0')
        assert end>=0,'Staff name exceeds the declared 255-byte capture budget'
        row.update(size=end+1,hex=data[:end+1].hex());rows.append(row)
    root=u32(bytes.fromhex(rows[0]['hex']))
    if root:
        header=reader.read([('restart-name-session-header',root,8)])[0];rows.append(header)
        states,count=struct.unpack('<II',bytes.fromhex(header['hex']))
        assert states and 1<=count<=32
        #00600761/60076B: signed WORD, then index*0x300.
        index=struct.unpack('<h',bytes.fromhex(rows[1]['hex']))[0]
        assert 0<=index<32
        label='restart-name-human-slot'
        slot=reader.read([(label,0xb74c26+index*0x300,4)])[0];rows.append(slot);module_labels.add(label)
        human=u32(bytes.fromhex(slot['hex']))
        if human:
            human_row=reader.read([('restart-name-human-id',human,4)])[0];rows.append(human_row)
            human_id=struct.unpack('<i',bytes.fromhex(human_row['hex']))[0]
            staff_count=struct.unpack('<i',bytes.fromhex(rows[2]['hex']))[0]
            selected=human_id-staff_count+16
            assert 0<=selected<count,'Original name alias query would report an invalid human index'
            head=reader.read([('restart-name-alias-header',states+selected*0xa6ef+0xa6e3,12)])[0];rows.append(head)
            data=bytes.fromhex(head['hex']);table,n=u32(data),u32(data,8)
            if table:
                assert n<=65536,'Name alias table exceeds the declared capture budget'
                rows+=reader.read([('restart-name-alias-rows-'+str(at),table+at,min(4050,n*30-at))
                                   for at in range(0,n*30,4050)])
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows])==rows,'Staff name inputs changed during held reads'
    return [dict(r,module=r['label'] in module_labels) for r in rows]
