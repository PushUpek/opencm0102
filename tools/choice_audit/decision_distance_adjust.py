#!/usr/bin/env python3
"""Byte, branch, call and constant audit for the next closed dispatcher span."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
    source=ROOT/'research/functions/decision-distance-adjust-static.json';data=json.loads(source.read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();sha=hashlib.sha256(pe).hexdigest();assert data['target_sha256']==sha
    nt=struct.unpack_from('<I',pe,60)[0];count=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
    def read(address,size):
        rva=address-0x400000
        for k in range(count):
            va,n,off=struct.unpack_from('<III',pe,nt+24+opt+40*k+12)
            if va<=rva and rva+size<=va+n:return pe[off+rva-va:off+rva-va+size]
        raise AssertionError(hex(address))
    cursor=0x711761;addresses={int(i['address'],16) for i in data['items']};calls=[];branches=[];stores=[]
    for i in data['items']:
        a=int(i['address'],16);b=bytes.fromhex(i['bytes']);assert a==cursor and read(a,len(b))==b;cursor+=len(b);op=i['instruction']
        if op.startswith('CALL '):calls.append(dict(site=f'{a:08X}',target=op.split()[1]))
        if op.startswith('J'):
            target=int(op.split()[1],16);assert target in addresses or target==0x7118ea;branches.append(dict(site=f'{a:08X}',target=f'{target:08X}'))
        if op.startswith(('MOV dword ptr [ESP','ADD dword ptr [ESP','FSTP ')):stores.append(dict(site=f'{a:08X}',instruction=op))
    assert cursor==0x7118ea
    constants=[]
    for a,n,value in [(0x968970,4,0.),(0x968930,8,3.),(0x967890,8,1.),(0x968968,8,.5),(0x9689a0,8,0.),(0x968a78,4,10.),(0x969560,4,50.),(0x96d840,4,150.)]:
        raw=read(a,n);actual=struct.unpack('<d' if n==8 else '<f',raw)[0];assert actual==value;constants.append(dict(address=f'{a:08X}',bytes=raw.hex(),width=n,value=actual))
    report=dict(target_sha256=sha,start=data['start'],end_exclusive=data['end_exclusive'],instructions=len(addresses),bytes=cursor-0x711761,all_instruction_bytes_match=True,all_branches_internal_or_join=True,calls=calls,branches=branches,stores=stores,constants=constants,source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),scope='Static closed-span contract only; no dynamic proof, power port or live coverage of this span implied.')
    (ROOT/'research/experiments/decision-distance-adjust-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
