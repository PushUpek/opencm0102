#!/usr/bin/env python3
"""Audit the late dispatcher gate, its two exit stack contracts, and clock division."""
import json,struct,hashlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
    pe=(ROOT/'game/cm0102.exe').read_bytes();sha=hashlib.sha256(pe).hexdigest();source=ROOT/'research/functions/decision-late-gate-static.json';data=json.loads(source.read_text());assert sha==data['target_sha256'];nt=struct.unpack_from('<I',pe,60)[0];n=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
    def read(a,size):
        for k in range(n):
            va,sz,off=struct.unpack_from('<III',pe,nt+24+opt+40*k+12);rva=a-0x400000
            if va<=rva and rva+size<=va+sz:return pe[off+rva-va:off+rva-va+size]
        raise AssertionError(hex(a))
    items=data['items'];addresses={int(i['address'],16) for i in items};cursor=0x7118ea;calls=[];branches=[];retpop={0x90cfc0:0,0x6d42a0:4,0x6ce310:28}
    mapping={int(i['address'],16):i for i in items}
    for i in items:
        a=int(i['address'],16);b=bytes.fromhex(i['bytes']);assert a==cursor and read(a,len(b))==b;cursor+=len(b);op=i['instruction']
        if op.startswith('CALL '):calls.append(dict(site=f'{a:08X}',target=op.split()[1]))
        if op.startswith('J'):
            target=int(op.split()[1],16);assert target in addresses or target in (0x711a87,0x7139cb);branches.append(dict(site=f'{a:08X}',target=f'{target:08X}'))
    assert cursor==0x711a87
    work=[(0x7118ea,0)];seen={};exits={}
    while work:
        a,delta=work.pop()
        if a not in mapping:exits.setdefault(f'{a:08X}',set()).add(delta);continue
        if a in seen:assert seen[a]==delta;continue
        seen[a]=delta;i=mapping[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
        if op.startswith('PUSH '):delta-=4
        if op.startswith('ADD ESP,'):delta+=int(op.split(',')[1],16)
        if op.startswith('CALL '):delta+=retpop[int(op.split()[1],16)]
        if op.startswith('J'):work.append((int(op.split()[1],16),delta))
        if not op.startswith('JMP '):work.append((fall,delta))
    assert exits=={'00711A87':{0},'007139CB':{-4}},exits
    helper=ROOT/'research/functions/decision-late-helper-static.json';h=json.loads(helper.read_text());assert h['total']==len(h['items'])==52
    for i in h['items']:assert read(int(i['address'],16),len(bytes.fromhex(i['bytes'])))==bytes.fromhex(i['bytes'])
    for v in range(-32768,32768):
        product=v*0x2e8ba2e9;high=product>>32;half=high>>1;result=half+((half&0xffffffff)>>31);expected=(abs(v)//11)*(-1 if v<0 else 1);assert result==expected
    report=dict(target_sha256=sha,start='007118EA',end_exclusive='00711A87',instructions=len(items),bytes=cursor-0x7118ea,all_bytes_match=True,branches=branches,calls=calls,exit_stack_deltas={a:sorted(d) for a,d in exits.items()},helper_instructions=52,helper_bytes=sum(len(bytes.fromhex(i['bytes'])) for i in h['items']),helper_all_bytes_match=True,clock_signed16_division_cases=65536,clock_division_mismatches=0,sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [source,helper,ROOT/'tools/choice_audit/decision_late_gate.py']},limitations=['Static instruction/CFG/ABI contract, not a dynamic oracle or port.','006D42A0 / 00600A50 have a separate eligibility oracle and port; this report only audits their static call boundary.','Early exit 007139CB carries one pushed argument; downstream action 0070EC80 is outside this contract.'])
    (ROOT/'research/experiments/decision-late-gate-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','branches')}))
if __name__=='__main__':main()
