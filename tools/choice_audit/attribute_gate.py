#!/usr/bin/env python3
"""Fingerprint the attribute/RNG gate and its floating constant in the original PE."""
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
    items=[i for i in export['assembly']['items']+export['assembly_tail']['items'] if 0x6c723b<=int(i['address'],16)<0x6c72c9]
    cursor=0x6c723b
    for i in items:
        raw=bytes.fromhex(i['bytes']);address=int(i['address'],16);assert address==cursor and read(address,len(raw))==raw;cursor+=len(raw)
    assert cursor==0x6c72c9 and read(0x967880,8).hex()=='9a9999999999b93f'
    calls=[dict(site=i['address'].upper(),target=i['instruction'].split()[-1].upper()) for i in items if i['instruction'].startswith('CALL ')]
    assert [c['target'] for c in calls]==['0X0090CFC0','0X006BCE80']
    report=dict(target_sha256=hashlib.sha256(pe).hexdigest(),start='006C723B',end_exclusive='006C72C9',instructions=len(items),bytes=cursor-0x6c723b,all_instruction_bytes_match=True,calls=calls,constant=dict(address='00967880',raw_hex=read(0x967880,8).hex(),significand=7205759403792794,binary_exponent=-56),scope='Static instruction/constant audit; bounded dynamic comparison reported separately')
    (ROOT/'research/experiments/choice-attribute-gate-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
