"""Read raw queue state and immutable commentary definitions at a held root."""
import struct

def capture_commentary(reader, raw):
    queue=struct.unpack_from('<I',raw,0x8f7a)[0]
    assert queue>=0x10000
    mutable=reader.read([(f'commentary-queue-{o}',queue+o,min(4096,0x2d6c-o)) for o in range(0,0x2d6c,4096)])
    official=struct.unpack_from('<I',raw,0xf5b6)[0]
    if official:mutable+=reader.read([('reception-official-context',official,64)])
    fixture=struct.unpack_from('<I',raw,0x4792)[0]
    if fixture:
        meta=reader.read([('commentary-meta-probe',fixture,0x1c)])[0]
        competition=struct.unpack_from('<I',bytes.fromhex(meta['hex']),0x18)[0]
        if competition:mutable+=reader.read([('commentary-competition-context',competition,0x4d)])
    defs=reader.read([(f'commentary-definitions-{o}',0xb68788+o,min(4096,677*18-o)) for o in range(0,677*18,4096)])
    data=b''.join(bytes.fromhex(r['hex']) for r in defs)
    plans={};definitions=[];addresses=[]
    for index in range(677):
        d=data[index*18:index*18+18];pointer,count,bound=struct.unpack_from('<Ihi',d,8)
        assert 0<=count<=1024,(index,count)
        definitions.append(dict(kind=d[0],urgent=d[2]!=0,history=struct.unpack_from('<b',d,4)[0],clear=d[7]!=0,count=count,bound=bound,weights=[0]*8))
        current=[]
        if count>1:
            assert pointer>=0x10000
            for j in range(count):
                address=pointer+j*272;plans[address]=(f'commentary-weight-{address:x}',address,2);current.append(address)
        addresses.append(current)
    assert len(plans)<=16000,'commentary dictionary exceeds declared graph budget'
    weights=reader.read(list(plans.values())) if plans else []
    values={r['address']:struct.unpack('<h',bytes.fromhex(r['hex']))[0] for r in weights}
    dictionary=dict(definitions=definitions,weights=[[values[a] for a in row] for row in addresses])
    readonly=[dict(r,module=0x400000<=r['address']<0xde7000) for r in defs+weights]
    return mutable,readonly,dictionary
