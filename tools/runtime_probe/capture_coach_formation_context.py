"""Capture raw formation banks and mutable statistics at an existing held root."""
import hashlib,json,struct


def write_coach_formation_context(reader,entry,prefix,stage):
    assert stage in ('input','output')
    records=reader.read([('formation-manager-root',0xde1d08,4)])
    manager=struct.unpack('<I',bytes.fromhex(records[0]['hex']))[0]
    assert manager, 'formation manager is not initialized'
    records+=reader.read([('formation-manager',manager,0x605)])
    header=bytes.fromhex(records[-1]['hex'])
    value=lambda offset:struct.unpack_from('<I',header,offset)[0]
    signed=lambda offset:struct.unpack_from('<i',header,offset)[0]
    counts={'default':signed(0x5fd),'custom':signed(0x5f5)}
    assert all(0<=n<=256 for n in counts.values()) and 0<sum(counts.values())<=256
    spans=[('formation-statistics',value(0),sum(counts.values())*40),
           ('formation-default-bank',value(0x5f9),counts['default']*6371),
           ('formation-custom-bank',value(0x5f1),counts['custom']*6371)]
    plan=[]
    for name,address,size in spans:
        if not size:continue
        assert 0x10000<=address<0x80000000-size
        plan += [(f'{name}-{offset}',address+offset,min(4096,size-offset))for offset in range(0,size,4096)]
    records+=reader.read(plan)
    # The caller holds all game threads. Keep a second complete read in
    # addition to each read_records.exe immediate duplicate read.
    assert reader.read([(r['label'],r['address'],r['size'])for r in records])==records
    packet=dict(format='cm-coach-formation-v1',held_entry=entry,counts=counts,template_bytes=6371,statistics_bytes=40,records=records)
    path=prefix.with_suffix('.formation-'+stage+'.json');assert not path.exists()
    encoded=(json.dumps(packet,separators=(',',':'))+'\n').encode();path.write_bytes(encoded)
    return dict(file=path.name,sha256=hashlib.sha256(encoded).hexdigest(),held_entry=entry,counts=counts,repeated_records_equal=True)
