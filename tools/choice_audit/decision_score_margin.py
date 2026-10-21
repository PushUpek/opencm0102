#!/usr/bin/env python3
"""Audit next closed dispatcher span: score margin and source-byte update."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
    pe=(ROOT/'game/cm0102.exe').read_bytes();sha=hashlib.sha256(pe).hexdigest();source=ROOT/'research/functions/decision-score-margin-static.json';data=json.loads(source.read_text());assert data['target_sha256']==sha
    nt=struct.unpack_from('<I',pe,60)[0];count=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
    def read(address,size):
        rva=address-0x400000
        for k in range(count):
            h=nt+24+opt+40*k;va,raw_size,offset=struct.unpack_from('<III',pe,h+12)
            if va<=rva and rva+size<=va+raw_size:return pe[offset+rva-va:offset+rva-va+size]
        raise AssertionError(hex(address))
    cursor=int(data['start'],16);calls=[];branches=[];stores=[];addresses={int(i['address'],16) for i in data['items']}
    for i in data['items']:
        address=int(i['address'],16);raw=bytes.fromhex(i['bytes']);assert address==cursor and read(address,len(raw))==raw;cursor+=len(raw);instruction=i['instruction']
        if instruction.startswith('CALL '):calls.append(dict(site=i['address'],target=instruction.split()[1]))
        if instruction.startswith('J'):
            target=int(instruction.split()[1],16);assert target in addresses or target==0x711761;branches.append(dict(site=i['address'],target=f'{target:08X}'))
        if instruction.startswith('MOV dword ptr [ESP') or instruction.startswith('DEC '):stores.append(dict(site=i['address'],instruction=instruction))
    assert cursor==0x711761 and all(not i['instruction'].startswith('F') for i in data['items'])
    report=dict(target_sha256=sha,start=data['start'],end_exclusive=data['end_exclusive'],instructions=len(data['items']),bytes=cursor-0x7116a7,all_instruction_bytes_match=True,all_branches_internal_or_join=True,calls=calls,branches=branches,stores=stores,source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),scope='Static next-span audit only; no dynamic coverage or Odin port implied')
    (ROOT/'research/experiments/decision-score-margin-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
