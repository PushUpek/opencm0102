#!/usr/bin/env python3
"""Static ESP/CFG and call inventory from complete original Ghidra exports."""
import hashlib,json,re,struct
from collections import Counter,deque
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def audit():
    source=ROOT/'research/functions/corridor-choice-static.json';proof=ROOT/'research/functions/choice-caller-abi-static.json'
    raw=json.loads(source.read_text())['functions']['0x006C6A30'];ins=raw['assembly']['items']+raw['assembly_tail']['items'];abi=json.loads(proof.read_text())
    original=ROOT/'game/cm0102.exe';assert digest(original)==abi['target_sha256']
    pe=original.read_bytes();nt=struct.unpack_from('<I',pe,0x3c)[0];sections=struct.unpack_from('<H',pe,nt+6)[0];optional=struct.unpack_from('<H',pe,nt+20)[0];base=struct.unpack_from('<I',pe,nt+24+28)[0]
    def read_va(address,size):
        rva=address-base
        for k in range(sections):
            h=nt+24+optional+40*k;va,raw_size,offset=struct.unpack_from('<III',pe,h+12)
            if va<=rva and rva+size<=va+raw_size:return pe[offset+rva-va:offset+rva-va+size]
        raise AssertionError(('unmapped file bytes',hex(address),size))
    for x in ins:assert read_va(int(x['address'],16),len(bytes.fromhex(x['bytes'])))==bytes.fromhex(x['bytes']),x
    for callee in abi['callees'].values():
        for x in callee['return_instructions']:assert read_va(int(x['address'],16),len(bytes.fromhex(x['bytes'])))==bytes.fromhex(x['bytes']),x
    assert read_va(0x6c875c,129)==bytes.fromhex(abi['switch_memory']['hex'])
    assert len(ins)==2093 and len({x['address'] for x in ins})==len(ins)
    by={int(x['address'],16):x for x in ins};positions={int(x['address'],16):i for i,x in enumerate(ins)}
    cleanup={int(a,16):v['cleanup_bytes'] for a,v in abi['callees'].items()}
    switch=bytes.fromhex(abi['switch_memory']['hex']);destinations=[int.from_bytes(switch[i:i+4],'little') for i in range(0,44,4)];indices=switch[44:129]
    assert len(indices)==85 and max(indices)<11 and all(d in by for d in destinations)
    successors={};gaps=[]
    for i,x in enumerate(ins):
        address=int(x['address'],16);size=len(bytes.fromhex(x['bytes']));next_address=address+size;t=x['instruction'];op=t.split()[0]
        if i+1<len(ins) and int(ins[i+1]['address'],16)!=next_address:gaps.append(dict(after=x['address'],next=ins[i+1]['address']))
        if op=='RET':edges=[]
        elif op=='JMP' and '[' in t:
            assert address==0x6c8348;edges=sorted(set(destinations))
        elif op.startswith('J'):
            target=int(t.split()[-1],16);edges=[target] if op=='JMP' else [target,next_address]
        else:edges=[next_address]
        assert all(a in by for a in edges),(x,edges)
        successors[address]=edges
    offsets={0x6c6a30:0};queue=deque(offsets)
    while queue:
        address=queue.popleft();x=by[address];t=x['instruction'];op=t.split()[0];delta=offsets[address]
        if op=='PUSH':delta-=4
        elif op=='POP':delta+=4
        elif t.startswith(('SUB ESP,','ADD ESP,')):
            amount=int(t.split(',')[1],0);delta+=amount if op=='ADD' else -amount
        elif op=='CALL':delta+=cleanup[int(t.split()[-1],16)]
        elif t.split(',')[0].split()[-1]=='ESP' and op in ('MOV','LEA','AND','XCHG'):raise AssertionError(('unsupported ESP mutation',x))
        if op=='RET':assert delta==0,(x,delta)
        for dest in successors[address]:
            if dest in offsets:assert offsets[dest]==delta,('inconsistent merge',hex(dest),offsets[dest],delta,x)
            else:offsets[dest]=delta;queue.append(dest)
    assert len(offsets)==len(ins),('unreachable instructions',len(offsets),len(ins))
    calls=[];writes=[];stack_refs=[];absolute=[];x87=[]
    for i,x in enumerate(ins):
        address=int(x['address'],16);t=x['instruction'];op=t.split()[0]
        if op=='CALL':
            target=t.split()[-1][2:].zfill(8);calls.append(dict(site=x['address'],target=target,entry_esp_delta=offsets[address],callee_cleanup_bytes=cleanup[int(target,16)],before=ins[max(0,i-8):i],after=ins[i+1:i+5]))
        destination=t.split(',',1)[0]
        if '[' in destination and 'ESP' not in destination and op in ('MOV','ADD','SUB','INC','DEC','AND','OR','XOR','FST','FSTP','FISTP'):writes.append(dict(**x,entry_esp_delta=offsets[address],before=ins[max(0,i-6):i]))
        for match in re.finditer(r'\[ESP(?: \+ (0x[0-9a-f]+))?\]',t):
            displacement=int(match.group(1) or '0',0);stack_refs.append(dict(site=x['address'],instruction=t,entry_relative_offset=offsets[address]+displacement))
        if re.search(r'0x[0-9a-f]{6,}',t) and '[' in t and not t.startswith('JMP'):absolute.append(x)
        if op.startswith('F'):x87.append(x)
    count=Counter(x['target'] for x in calls)
    assert len(calls)==89 and len(count)==24 and len(writes)==7 and len(x87)==292 and count['0090cfc0']==9 and count['00945640']==24
    constants={}
    for x in x87:
        match=re.search(r'\[0x([0-9a-f]+)\]',x['instruction'])
        if match:
            address=int(match.group(1),16);size=8 if 'double ptr' in x['instruction'] else 4
            data=read_va(address,size);key=f'{address:08x}'
            if key not in constants:constants[key]=dict(size=size,raw_le=data.hex(),value=struct.unpack('<d' if size==8 else '<f',data)[0],sites=[])
            assert constants[key]['size']==size
            constants[key]['sites'].append(x['address'])
    report=dict(target_sha256=abi['target_sha256'],original_instruction_bytes_verified=True,scope='Static CFG/ESP consistency and direct-call inventory, not runtime coverage or a complete caller port',instruction_count=len(ins),cfg_instruction_count=len(offsets),cfg_edges=sum(map(len,successors.values())),layout_gaps=gaps,call_sites=len(calls),direct_targets=len(count),calls_by_target=dict(sorted(count.items())),calls=calls,nonstack_writes=writes,stack_references=stack_refs,x87_instruction_count=len(x87),x87_constants=constants,x87_instructions=x87,absolute_or_large_displacement_memory=absolute,switch_targets=[f'{x:08x}' for x in destinations],selector_switch=[dict(selector=i+6,branch_index=v,target=f'{destinations[v]:08x}') for i,v in enumerate(indices)],return_esp_offsets={x['address']:offsets[int(x['address'],16)] for x in ins if x['instruction'].startswith('RET')},source_sha256={str(p.relative_to(ROOT)):digest(p) for p in (source,proof,Path(__file__))})
    out=ROOT/'research/experiments/choice-caller-audit.json';out.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:report[k] for k in ('instruction_count','cfg_instruction_count','cfg_edges','call_sites','direct_targets','calls_by_target','x87_instruction_count','return_esp_offsets')}))
if __name__=='__main__':audit()
