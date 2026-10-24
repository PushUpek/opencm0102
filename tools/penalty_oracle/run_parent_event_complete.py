#!/usr/bin/env python3
"""N1-N50 real419AD0 preparation; O1-O50 full parent through that helper."""
import ast,json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_parent_event_registered import audit as audit_previous,mutate
from run_parent_event_club import TOPOLOGIES,PATTERNS
WORDS=[-32768,-1,0,7499,7500,7501,10000,32767,-2,7502]
PROFILES=['both_null','same_identity','distinct_identities','all_identity_pairs','source_target_null']

def audit():
    a=audit_previous();a.pop('actual_boundary');pe=(ROOT/'game/cm0102.exe').read_bytes()
    d=json.loads((ROOT/'research/functions/parent-event-followup-static.json').read_text());counts={};rel=set()
    for start,block in d['functions'].items():
        out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
        actual={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert actual=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(actual)
        for i in block['items']:
            raw=bytes.fromhex(i['bytes']);assert read_va(pe,i['address'],len(raw))==raw
            if i['instruction'].startswith(('call','j')):continue
            for t in re.findall(r'0x([0-9a-f]+)',i['instruction']):
                v=int(t,16)
                if 0x400000<=v<0xe00000:
                    off=raw.find(v.to_bytes(4,'little'))
                    if off>=0:rel.add((i['address']+off,v))
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/parent_event_followup_relocations.inc').read_text()
    return dict(prior_instruction_audits=a,followup_instructions=counts,actual_boundary='786780 and7863F0 attempted calls captured; their bodies not executed',payload_observer='419BEA wraps real final785790 setter and copies222 bytes; no message replacement')

def build(stem,cases,row,prefix):
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000',f'tools/penalty_oracle/{stem}.c','-o',f'build/{stem}_oracle.exe'])
    paths=[ROOT/'build'/f"{stem.replace('_','-')}-{s}.bin" for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{stem}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==prefix+cases*row
    run([ODIN,'build',f'tools/check_{stem}','-o:none',f'-out:build/check_{stem}'])
    checker=ROOT/f'build/check_{stem}';output,_=run([str(checker),str(paths[0])]);return paths,raw,checker,output

def attempts(b,message_at,calls_at,count):
    result=Counter();seen=[]
    if any(b[message_at:message_at+222]):result['prepared_messages']=1
    for j in range(count):
        site,kind,target=struct.unpack_from('<3I',b,calls_at+j*12);seen.append((site,kind,target));result['attempted_calls']+=1;result['broadcast_calls']+=kind==1;result['targeted_calls']+=kind==2;result['null_targeted_calls']+=kind==2 and target==0
        assert site in [0x419c05,0x419c26,0x419c42] and kind in [1,2] and target in [0,1,2]
    assert len(seen)==len(set(seen))
    if count==2:assert seen[0][2]!=seen[1][2]
    return result

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET;a=audit();reports=[]
    paths,raw,checker,output=build('parent_event_followup',12800,330,12);groups=[Counter() for _ in range(50)]
    for k in range(12800):
        b=raw[12+k*330:12+(k+1)*330];v=struct.unpack_from('<20I',b);count=struct.unpack_from('<I',b,326)[0];c=groups[k//256];c['cases']+=1;c.update(attempts(b,80,302,count));assert v[0]==k and v[1]==k//256
        active=all(v[j] for j in [2,3,4,5]);assert bool(any(b[80:302]))==active
        if not active:assert count==0
        elif WORDS[k//1280]>7500:assert count==1 and struct.unpack_from('<3I',b,302)==(0x419c05,1,0)
        else:assert count==int(v[14]!=0)+int(v[14]!=v[15])
        if active:
            assert struct.unpack_from('<I',b,80)[0]==3013
            assert struct.unpack_from('<i',b,80+5+6*4)[0]==struct.unpack('<b',bytes([v[12]&255]))[0]
            assert struct.unpack_from('<i',b,80+5+7*4)[0]==struct.unpack('<h',struct.pack('<H',v[13]&65535))[0]
    tests=[((off%50)*256+(off*13)%256,off) for off in range(80,330)]+[(g*256+255,off) for g in range(50) for off in [80,85,113,302,326]]
    mutate(paths,raw,checker,12,330,tests)
    report=dict(target_sha256=TARGET,series='N1-N50',cases=12800,mismatches=0,completed_bounded_substeps=50,checker_output=output,repeat_identical=True,mutations_detected=len(tests),real_419AD0_constructor_setters=True,ABI_CW_TOP_SEH_and_all_input_buffers_preserved=True,counts={key:sum(c[key] for c in groups) for key in ['cases','prepared_messages','attempted_calls','broadcast_calls','targeted_calls','null_targeted_calls']},scenarios=[dict(number=g+1,aux_word=WORDS[g//5],profile=PROFILES[g%5],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),limitations=['786780/7863F0 are capture boundaries, not queue deliveries. Targeted null is a helper attempt only.','Canonical valid source/name/club/aux/nation records; no arbitrary invalid pointers.','Final setter observer records prepared payload even when no downstream call is attempted.'])
    reports.append(('followup',report))
    paths,raw,checker,output=build('parent_event_complete',9600,5108,204012);assert raw[12:204012]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    groups=[Counter() for _ in range(50)];sites=Counter();refills=set();aux_sides=set();routes=set()
    for k in range(9600):
        b=raw[204012+k*5108:204012+(k+1)*5108];v=struct.unpack_from('<12I',b);p=struct.unpack_from('<8I',b,4540);o=struct.unpack_from('<6I',b,4516);x=struct.unpack_from('<12I',b,4642);tail=struct.unpack_from('<16I',b,4770);count=struct.unpack_from('<I',b,5104)[0];c=groups[k//192];c['cases']+=1;c[f'precision_{[24,53,64][p[0]]}']+=1;c['updates']+=p[7]==3;c['draws']+=o[0];c['relation_calls']+=o[1];c['followup_entries']+=tail[7];c['appends']+=tail[0]>x[4];c['node_failures']+=tail[7] and x[6];c.update(attempts(b,4858,5080,count));assert p[5]==0
        active=bool(p[7] and v[2]);assert bool(any(b[4858:5080]))==active
        if active:aux_sides.add(struct.unpack_from('<h',b,4582)[0]>7500);routes.add(tail[9])
        if not p[7]:assert count==0 and tail[7]==0
        for j in range(o[0]):
            site,bound,value,before,after=struct.unpack_from('<IiiII',b,680+j*20);sites[site]+=1
            if before==50999 and after==0:refills.add(site)
        if k%3==0:
            triple=[raw[204012+(k+j)*5108:204012+(k+j+1)*5108] for j in range(3)]
            assert len({t[4:4540] for t in triple})==1 and len({t[4642:] for t in triple})==1
    assert aux_sides=={False,True} and routes=={1,2,4} and refills==set(sites)
    fields=list(range(488,4540,4))+[44,4568]+list(range(4578,4642))+list(range(4690,4834))+list(range(4858,5108))
    tests=[((j%50)*192+(j%64)*3+(j%3),off) for j,off in enumerate(fields)]+[(g*192+63*3+pc,off) for g in range(50) for pc in range(3) for off in [488,680,4690,4858,5080,5104]]
    mutate(paths,raw,checker,204012,5108,tests)
    report=dict(target_sha256=TARGET,series='O1-O50',cases=9600,logical_fixtures=3200,precisions=[24,53,64],mismatches=0,completed_bounded_substeps=50,checker_output=output,repeat_identical=True,mutations_detected=len(tests),real_419840_and_419AD0=True,original_419AD0_entry_unpatched=True,observed_unobserved_full_state_identical=True,ABI_CW_TOP_SEH_and_guards_preserved=True,counts={key:sum(c[key] for c in groups) for key in ['cases','updates','draws','relation_calls','followup_entries','appends','node_failures','prepared_messages','attempted_calls','broadcast_calls','targeted_calls','null_targeted_calls']},draw_sites={f'{s:08x}':n for s,n in sites.items()},refill_sites=[f'{s:08x}' for s in sorted(refills)],scenarios=[dict(number=g+1,topology=TOPOLOGIES[g//5],relations=PATTERNS[g%5],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),limitations=['786780/7863F0 bodies not executed: message preparation and attempted recipients only, not delivered notifications.','Auxiliary is separate from source: source61==source writes overlap source+8/+C name pointers that419AD0 dereferences. That prior alias domain is deliberately excluded here.','Canonical M source/club policy retained. Allocator944CF1 is guarded WindowsHeap adapter; atexit registration captured.','No full live/parent-reaction/outer-queue/expiry proof, payload allocation failure or arbitrary pointer aliases.'])
    reports.append(('complete',report))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    old=json.loads((ROOT/'research/experiments/parent-event-registered-result.json').read_text())['sources_sha256']
    sources=list(old)+['src/sim/records/parent_event_followup.odin','src/sim/records/parent_event_complete.odin','tools/check_parent_event_followup/main.odin','tools/check_parent_event_complete/main.odin','tools/penalty_oracle/parent_event_followup.c','tools/penalty_oracle/parent_event_complete.c','tools/penalty_oracle/run_parent_event_complete.py','tools/penalty_oracle/parent_event_followup_relocations.inc','research/functions/parent-event-followup-static.json']
    manifest={s:digest(ROOT/s) for s in sources}
    for stem,report in reports:
        report['sources_sha256']=manifest;report['audit']=a;(ROOT/f'research/experiments/parent-event-{stem}-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios','audit']},indent=2))
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_complete.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
if __name__=='__main__':main()
