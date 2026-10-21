#!/usr/bin/env python3
"""Fingerprint subsequent caller score blocks against the original PE."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
BLOCKS=[('near',0x6c7fa1,0x6c8257,[]),('final',0x6c8257,0x6c86e9,[]),('route',0x6c7c54,0x6c7fa1,[(0x967890,'d',1.0),(0x968968,'d',0.5),(0x968940,'d',1.5),(0x96d3f4,'f',-500.0),(0x96d3f0,'f',-200.0),(0x968960,'f',100.0)]),('source-box',0x6c79d5,0x6c7aaa,[(0x968950,'d',2.0),(0x96d3f8,'f',-20000.0)]),('cross',0x6c7aaa,0x6c7c54,[(0x968960,'f',100.0),(0x96d1a8,'f',500.0),(0x96afc4,'f',0.10000000149011612),(0x96d408,'f',3000.0)])]
def main():
    pe=(ROOT/'game/cm0102.exe').read_bytes();nt=struct.unpack_from('<I',pe,60)[0];count=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
    def read(address,size):
        rva=address-0x400000
        for k in range(count):
            h=nt+24+opt+40*k;va,raw_size,offset=struct.unpack_from('<III',pe,h+12)
            if va<=rva and rva+size<=va+raw_size:return pe[offset+rva-va:offset+rva-va+size]
        raise AssertionError(hex(address))
    export=json.loads((ROOT/'research/functions/corridor-choice-static.json').read_text())['functions']['0x006C6A30']
    all_items=export['assembly']['items']+export['assembly_tail']['items']
    for name,start,end,constants in BLOCKS:
        items=[i for i in all_items if start<=int(i['address'],16)<end];cursor=start
        for i in items:
            raw=bytes.fromhex(i['bytes']);assert int(i['address'],16)==cursor and read(cursor,len(raw))==raw;cursor+=len(raw)
        assert cursor==end
        values=[]
        for a,kind,expected in constants:
            raw=read(a,struct.calcsize(kind));value=struct.unpack('<'+kind,raw)[0];assert value==expected
            values.append(dict(address=f'{a:08X}',kind=kind,raw_hex=raw.hex(),value=value))
        calls=[dict(site=i['address'].upper(),target=i['instruction'].split()[-1].upper()) for i in items if i['instruction'].startswith('CALL ')]
        report=dict(target_sha256=hashlib.sha256(pe).hexdigest(),start=f'{start:08X}',end_exclusive=f'{end:08X}',instructions=len(items),bytes=end-start,all_instruction_bytes_match=True,calls=calls,constants=values,scope='Static block inventory; dynamic validation is reported separately')
        (ROOT/f'research/experiments/choice-{name}-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
