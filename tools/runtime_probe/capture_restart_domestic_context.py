"""Raw domestic-league dependencies at a held match root; no helper results."""
import struct


def capture_restart_domestic_context(reader, raw):
    u32=lambda data,at=0:struct.unpack_from('<I',data,at)[0]
    fixture=u32(raw,0x4792)
    assert fixture
    rows=reader.read([('restart-domestic-fixture',fixture,80),
                      ('restart-domestic-league-root',0xadadfc,4)])
    meta=bytes.fromhex(rows[0]['hex']);table=u32(bytes.fromhex(rows[1]['hex']))
    index=u32(meta)
    assert index<65536 and table
    competition=u32(meta,0x14)
    if competition:
        rows+=reader.read([('restart-domestic-competition',competition,0x6b)])
    slot=reader.read([('restart-domestic-slot',table+index*4,4)])[0]
    rows.append(slot);league=u32(bytes.fromhex(slot['hex']))
    if league:
        league_row=reader.read([('restart-domestic-league',league,0x40)])[0]
        rows.append(league_row);stats=u32(bytes.fromhex(league_row['hex']),8)
        if stats:
            # 004A4850 consumes +0C array, +14 count, +18 order and +566 cache.
            header=reader.read([('restart-domestic-stats',stats,0x56a)])[0]
            rows.append(header);data=bytes.fromhex(header['hex'])
            array,count,cache=u32(data,0x0c),u32(data,0x14),u32(data,0x566)
            assert count<=128,'Domestic standings exceed the declared capture budget'
            assert array or count==0
            if count:
                rows+=reader.read([('restart-domestic-row-'+str(i),array+i*0x76,0x76) for i in range(count)])
            if cache:
                rows+=reader.read([('restart-domestic-cache',cache,0x76)])
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows])==rows, 'Domestic context changed during the held read'
    return [dict(r,module=r['label']=='restart-domestic-league-root') for r in rows]
