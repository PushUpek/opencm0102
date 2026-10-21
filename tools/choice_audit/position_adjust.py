#!/usr/bin/env python3
"""Fingerprint the position/attribute block and its floating constant in the original PE."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
    pe=(ROOT/'game/cm0102.exe').read_bytes();nt=struct.unpack_from('<I',pe,60)[0];count=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
    def read(address,size):
        rva=address-0x400000
        for k in range(count):
            h=nt+24+opt+40*k;va,raw_size,offset=struct.unpack_from('<III',pe,h+12)
            if va<=rva and rva+size<=va+raw_size:return pe[offset+rva-va:offset+rva-va+size]
        raise AssertionError(hex(address))
    export=json.loads((ROOT/'research/functions/corridor-choice-static.json').read_text())['functions']['0x006C6A30']
    items=[i for i in export['assembly']['items']+export['assembly_tail']['items'] if 0x6c711a<=int(i['address'],16)<0x6c723b]
    cursor=0x6c711a
    for i in items:
        raw=bytes.fromhex(i['bytes']);address=int(i['address'],16);assert address==cursor and read(address,len(raw))==raw;cursor+=len(raw)
    assert cursor==0x6c723b and struct.unpack('<d',read(0x96d410,8))[0]==-5.0
    assert struct.unpack('<d',read(0x9688a0,8))[0]==5.0
    calls=[dict(site=i['address'].upper(),target=i['instruction'].split()[-1].upper()) for i in items if i['instruction'].startswith('CALL ')]
    assert [c['target'] for c in calls]==['0X006F5B20','0X00945640','0X00945640','0X0070DF40','0X007163C0','0X007163C0','0X007163C0','0X007163C0']
    report=dict(target_sha256=hashlib.sha256(pe).hexdigest(),start='006C711A',end_exclusive='006C723B',instructions=len(items),bytes=cursor-0x6c711a,all_instruction_bytes_match=True,calls=calls,constant=dict(address='0096D410',raw_hex=read(0x96d410,8).hex(),value=-5.0),positive_square_constant=dict(address='009688A0',raw_hex=read(0x9688a0,8).hex(),value=struct.unpack('<d',read(0x9688a0,8))[0]),scope='Static instruction/constant audit; bounded dynamic comparison reported separately')
    (ROOT/'research/experiments/choice-position-adjust-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
