#!/usr/bin/env python3
"""Verify every exported shot instruction and the 14-entry switch table."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
TARGET='0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86'
def main():
    pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==TARGET
    nt=struct.unpack_from('<I',pe,60)[0];count=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
    def read(address,size):
        rva=address-0x400000
        for k in range(count):
            at=nt+24+opt+40*k;va,raw_size,offset=struct.unpack_from('<III',pe,at+12)
            if va<=rva and rva+size<=va+raw_size:return pe[offset+rva-va:offset+rva-va+size]
        raise AssertionError(hex(address))
    source=ROOT/'research/functions/shot-score-static.json';items=json.loads(source.read_text())['items'];addresses={int(i['address'],16) for i in items};cursor=0x700bd0;calls={};rng=[];conversions=[]
    for item in items:
        address=int(item['address'],16);raw=bytes.fromhex(item['bytes']);assert address==cursor and read(address,len(raw))==raw;cursor+=len(raw)
        if item['instruction'].startswith('CALL '):
            target=item['instruction'].split()[1];calls.setdefault(target,[]).append(item['address'])
            if target=='0x0090cfc0':rng.append(item['address'])
            if target=='0x00945640':conversions.append(item['address'])
    assert cursor==0x701fdf
    targets=list(struct.unpack('<14I',read(0x701fe0,56)));assert all(t in addresses for t in targets)
    selectors=read(0x702018,56);assert max(selectors)<14
    report=dict(target_sha256=TARGET,start='00700BD0',end_exclusive='00701FDF',instructions=len(items),bytes=cursor-0x700bd0,all_instruction_bytes_match=True,calls=calls,RNG_sites=rng,conversion_sites=conversions,switch_targets=[f'{v:08X}' for v in targets],switch_selectors_hex=selectors.hex(),source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),limitations=['Static instruction and switch-table fingerprint; no dynamic coverage implied.','Diagnostic error-reporting path is inventoried, not exercised by valid shot-selection fixtures.'])
    (ROOT/'research/experiments/shot-score-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('calls','RNG_sites','conversion_sites','switch_selectors_hex')}))
if __name__=='__main__':main()
