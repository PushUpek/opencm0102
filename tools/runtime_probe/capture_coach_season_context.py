"""Same-held raw008C7260 season flags/table; never call a game helper."""
import struct
import json
import hashlib


def capture_coach_season_context(reader,raw):
    assert len(raw)==65536
    u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
    rows=reader.read([('coach-season-root',0xde1f54,4),
                      ('coach-season-staff-limit',0xae2364,4)])
    manager=u32(bytes.fromhex(rows[0]['hex']));limit=u32(bytes.fromhex(rows[1]['hex']))
    assert manager and 16<=limit<=1000000,'Invalid season manager or staff extent'
    header=reader.read([('coach-season-flags-base',manager+0x86e,4),
                        ('coach-season-table-header',manager+0x93a,8)])
    rows+=header;flags=u32(bytes.fromhex(header[0]['hex']))
    table,count=struct.unpack('<II',bytes.fromhex(header[1]['hex']))
    assert flags and count<=200000 and (not count or table),'Invalid bounded season table'
    staff=sorted({u32(raw,0x4796+j*446+0x69)for j in range(40)}-{0})
    ids=reader.read([('coach-season-player-id-'+hex(token),token,4)for token in staff]);rows+=ids
    indices=sorted({u32(bytes.fromhex(row['hex']))for row in ids})
    assert all(index<0x80000000 for index in indices),'Negative staff index'
    entries=reader.read([('coach-season-player-flags-'+str(index),flags+index*8,8)
                         for index in indices if index<limit]);rows+=entries
    # Generated staff return before reading flags. Unset bit20 returns before
    # bsearch; no table bytes are needed for that actual branch.
    needs_table=any(bytes.fromhex(row['hex'])[0]&0x20 for row in entries)
    if needs_table:
        #008C7560/0053D740 only follow a positive flag/table lookup. Capture
        #raw nationality pointers,ID and classification; never a helper result.
        active={int(row['label'].removeprefix('coach-season-player-flags-'))
                for row in entries if bytes.fromhex(row['hex'])[0]&0x20}
        nationality=reader.read([('coach-season-nationality-'+str(u32(bytes.fromhex(row['hex']))),
                                  row['address']+0x1a,8)
                                 for row in ids if u32(bytes.fromhex(row['hex']))in active])
        rows+=nationality
        nations=set()
        for row in nationality:
            primary,secondary=struct.unpack('<II',bytes.fromhex(row['hex']))
            assert primary,'NULL primary nationality in reached positive season branch'
            nations.add(primary)
            if secondary:nations.add(secondary)
        rows+=reader.read([('coach-season-special-nationality-id',0x9cf4ac,4)])
        rows+=reader.read([(label,at,size)for nation in sorted(nations)
                          for label,at,size in [('coach-season-nationality-id-'+hex(nation),nation,4),
                                                ('coach-season-nationality-class-'+hex(nation),nation+0x7f,1)]])
        rows+=reader.read([('coach-season-table-'+str(start),table+start*14,min(100,count-start)*14)
                           for start in range(0,count,100)])
    assert reader.read([(r['label'],r['address'],r['size'])for r in rows])==rows,'Season inputs changed during held reads'
    modules={'coach-season-root','coach-season-staff-limit','coach-season-special-nationality-id'}
    return [dict(row,module=row['label'] in modules)for row in rows]


def write_coach_season_context(reader,entry,prefix,phase,raw):
    assert phase in ('input','output')
    rows=capture_coach_season_context(reader,raw)
    packet=dict(records=rows,reread_equal=True,stride=14,scope='Raw held season manager,player IDs,flags and conditional table. No helper answer.')
    path=prefix.with_suffix('.coach-season-'+phase+'.json')
    with path.open('x')as handle:handle.write(json.dumps(packet,separators=(',',':'))+'\n')
    return dict(file=path.name,sha256=hashlib.sha256(path.read_bytes()).hexdigest(),held_entry=entry)
