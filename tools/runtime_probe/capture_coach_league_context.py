"""Raw held-entry graph for006E1318/0048F150; no helper result capture."""
import struct


def capture_coach_league_context(reader, raw):
    u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
    s16=lambda b,at=0:struct.unpack_from('<h',b,at)[0]
    s8=lambda b,at=0:struct.unpack_from('<b',b,at)[0]
    rows=[];seen={}
    def read(label,address,size,module=False):
        assert address and 0<size<=4096
        key=(address,size)
        if key in seen:return seen[key]
        row=reader.read([(label,address,size)])[0]
        rows.append(dict(row,module=module));data=bytes.fromhex(row['hex']);seen[key]=data
        return data
    root=read('coach-league-table-root',0xadadfc,4,True)
    fixture=read('coach-league-fixture',u32(raw,0x4792),80)
    league_index=struct.unpack_from('<i',fixture)[0]
    read('coach-league-special-root',0xb74434,4,True)
    manager=read('coach-league-secondary-root',0xae2c74,4,True)
    read('coach-league-competition-count',0xae2378,4,True)
    for address in [0x9cf794,0x9cf684,0x9cf798,0x9cf6b0,0x9cf5d8,0x9cf548]:
        read('coach-league-special-id-'+hex(address),address,4,True)
    if u32(manager):read('coach-league-secondary-header',u32(manager),8)
    if league_index>=0:
        assert league_index<65536 and u32(root)
        slot=read('coach-league-table-slot',u32(root)+league_index*4,4)
        if u32(slot):
            league=u32(slot);head=read('coach-league-main',league,0xb5)
            competition=u32(head,4)
            if competition:read('coach-league-competition-id',competition,4)
            last=s8(head,0x30)
            assert last<=127
            leagues=[(league,head)]
            if last>=0:
                table=u32(head,0xc);assert table
                entries=read('coach-league-children',table,(last+1)*4)
                leagues += [(u32(entries,i*4),read('coach-league-child-'+str(i),u32(entries,i*4),0xb5))for i in range(last+1)]
            for ordinal,(address,data) in enumerate(leagues):
                count=s16(data,0x3e);kind=data[0x43]
                assert -32768<=count<=512
                if count>0 and kind in (1,2):
                    pointer=u32(data,0xa7 if kind==1 else 0xb1);stride=6 if kind==1 else 59
                    if pointer:
                        for i in range(count):read('coach-league-members-'+str(ordinal)+'-'+str(i),pointer+i*stride,stride)
            #004A4850 receives only the main league's standings object.
            stats=u32(head,8)
            if stats:
                data=read('coach-league-stats',stats,0x56a)
                count=u32(data,0x14);array=u32(data,0xc);cache=u32(data,0x566)
                assert count<=128 and (array or not count)
                for i in range(count):read('coach-league-standing-'+str(i),array+i*0x76,0x76)
                if cache:read('coach-league-standing-cache',cache,0x76)
    repeated=reader.read([(r['label'],r['address'],r['size'])for r in rows])
    assert repeated==[{k:v for k,v in r.items()if k!='module'}for r in rows], 'Coach league graph changed while held'
    return rows
