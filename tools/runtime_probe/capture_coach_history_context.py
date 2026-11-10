"""Raw history graph for006E2F20 at the same held root; no computed ratings."""
import struct

def capture_coach_history_context(reader, rows):
    u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
    i32=lambda b,at=0:struct.unpack_from('<i',b,at)[0]
    result=reader.read([('coach-history-player-count',0xae236c,4),
                        ('coach-history-manager-root',0xb74350,4)])
    count=i32(bytes.fromhex(result[0]['hex']))
    manager=u32(bytes.fromhex(result[1]['hex']))
    assert 0<=count<=1000000 and manager, 'Invalid or unavailable history manager'
    header=reader.read([('coach-history-manager',manager,0x34)])[0]
    result.append(header);raw=bytes.fromhex(header['hex'])
    records_base,index_base=u32(raw,4),u32(raw,0x30)
    assert index_base or count==0
    infos={}
    for row in rows:
        if row['label'].startswith('staff-'):
            pointer=u32(bytes.fromhex(row['hex']),0x61)
            if pointer:infos.setdefault(pointer,row['label'][6:])
    info_rows=reader.read([('coach-history-info-'+label,address,70) for address,label in sorted(infos.items())])
    result+=info_rows
    player_ids=set()
    for row in info_rows:
        index=i32(bytes.fromhex(row['hex']))
        assert index>=0, 'Negative player index would access outside the history graph'
        if index<count:player_ids.add(index)
    index_rows=reader.read([('coach-history-index-'+str(index),index_base+index*39,39) for index in sorted(player_ids)])
    result+=index_rows;indices=set()
    for row in index_rows:
        data=bytes.fromhex(row['hex'])
        for kind in range(6):
            index=i32(data,kind*4)
            if index>=0:
                assert index<1000000, 'History record index exceeds the declared capture budget'
                indices.add(index)
    assert records_base or not indices
    result+=reader.read([('coach-history-record-'+str(index),records_base+index*32,32) for index in sorted(indices)])
    assert len(result)<=324, 'Coach history graph exceeds the declared capture budget'
    assert reader.read([(r['label'],r['address'],r['size']) for r in result])==result, \
        'History context changed during the held root'
    # Physical root rows are normalized by the existing input preparer. The
    # two EXE globals must retain their module-address identity as well.
    return [dict(r,module=r['label'] in {'coach-history-player-count','coach-history-manager-root'}) for r in result]
