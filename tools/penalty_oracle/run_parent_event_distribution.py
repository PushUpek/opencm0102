#!/usr/bin/env python3
"""P1-P50 recipient selection; Q1-Q50 real3013 existing-ring distribution."""
import ast,json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_parent_event_registered import mutate
NAMES=['none_active','all_active']+[f'only_staff_{j}' for j in range(16)]+['flag_2','flag_255','even_staff','odd_staff','mixed_exact_flags','all_with_mixed_clubs','sweeping_flags']
assert len(NAMES)==25

def audit():
    pe=(ROOT/'game/cm0102.exe').read_bytes();assert digest(ROOT/'game/cm0102.exe')==TARGET
    d=json.loads((ROOT/'research/functions/parent-event-distribution-static.json').read_text());counts={};rel=set()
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
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/parent_event_distribution_relocations.inc').read_text()
    assert read_va(pe,0x7852f6,11)==bytes.fromhex('3dc50b00000f8420fcffff')
    return dict(instructions=counts,absolute_operands=len(rel),real3013_classification_zero_branch=True,diagnostic_boundary='944CFF/90D130/944C9F/5E8290 adapters return0 and count calls; no real diagnostic text formatting',queue_existing_only=True)

def main():
    a=audit()
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_distribution.c','-o','build/parent_event_distribution_oracle.exe'])
    run([ODIN,'build','tools/check_parent_event_distribution','-o:none','-out:build/check_parent_event_distribution'])
    checker=ROOT/'build/check_parent_event_distribution';reports=[]
    for mode,series in [('route','P'),('queue','Q')]:
        paths=[ROOT/'build'/f'parent-event-distribution-{mode}-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
        for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_distribution_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),mode])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+12800*4370
        output,_=run([str(checker),str(paths[0])]);groups=[Counter() for _ in range(50)];staff=set();stops=set();positions=set();return_values=set();classification=set();wraps=0
        for k in range(12800):
            b=raw[12+k*4370:12+(k+1)*4370];v=struct.unpack_from('<8I',b);o=struct.unpack_from('<5I',b,590);c=groups[k//256];c['cases']+=1;c['selected']+=o[0];c['queue_writes']+=o[4];c['diagnostic_calls']+=o[3];return_values.add(o[1]);assert v[0]==k and v[1]==k//256
            if v[2]==0 and v[3]==0:assert o[0]==0 and o[1]==0 and o[3]==4 and b[80:303]==b[303:526]
            else:assert b[525]==(4 if v[2] else 2) and o[3]==0
            selected=list(struct.unpack_from('<16I',b,526))[:o[0]];staff.update(selected);assert selected==sorted(set(selected))
            if mode=='route':
                assert o[2]==v[5] and o[4]==0
                if v[4] and o[0]==v[4]:c['controlled_stops']+=1;stops.add(v[4]);assert o[1]==0
            else:
                c['deduplicated']+=o[0]-o[4]
                if o[0]:classification.add(b[307]);assert b[307]==0
                if o[2]<v[5]:wraps+=1
            for j in range(16):
                initial=((k%256)*13+j*7)%100;base,next_pos,unread=struct.unpack_from('<3I',b,610+j*12);assert base==j*100 and base<=next_pos<base+100;positions.add(initial)
                changed=next_pos!=base+initial
                if mode=='queue':assert changed==bool(b[802+j*223:802+(j+1)*223]!=bytes([0xa5])*218+struct.pack('<I',v[7])+bytes([0xa5]))
                c['position_wraps']+=changed and initial==99
        assert staff==set(range(16)) and positions==set(range(100))
        if mode=='route':assert stops==set(range(1,17))
        else:assert classification=={0} and wraps>0
        tests=[((j%50)*256+(j*13)%256,off) for j,off in enumerate(range(303,4370,4))]+[((j%50)*256+255,303+j) for j in range(223)]
        tests += [(g*256+255,off) for g in range(50) for off in [303,525,526,590,598,606,610,802]]
        mutate(paths,raw,checker,12,4370,tests)
        report=dict(target_sha256=TARGET,series=f'{series}1-{series}50',cases=12800,mismatches=0,completed_bounded_substeps=50,checker_output=output,repeat_identical=True,mutations_detected=len(tests),real_786780_and_7863F0=True,real_785D40_classification_copy_5FD210=mode=='queue',observed_unobserved_ring_message_partitions_counter_identical=True,ABI_CW_TOP_SEH_and_recipient_buffers_preserved=True,counts={key:sum(c[key] for c in groups) for key in ['cases','selected','queue_writes','diagnostic_calls','controlled_stops','deduplicated','position_wraps']},counter_wrap_fixtures=wraps,return_values=sorted(return_values),staff_indices=sorted(staff),initial_positions=sorted(positions),controlled_stop_ordinals=sorted(stops),scenarios=[dict(number=g+1,mode='broadcast' if g//25 else 'targeted',profile=NAMES[g%25],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),audit=a,limitations=['Standalone distribution of type3013, not yet composed with419840/419AD0 or reaction81.','16 valid canonical staff IDs16..31/count32, exact active byte1, two club fields with nation identity tokens.','Diagnostic formatting functions are adapters; null-target behavior verified only through guarded return, call count and message preservation.','P uses controlled785D40 success/failure returns; Q executes real785D40 in existing16x100-slot partitions.','Q uses actual5FD210 with all human9A01 flags0 and DD6BEC=0; renderer784100 trapped, not executed. No allocation/new partition/formatting/live proof.'])
        reports.append((mode,report))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/parent_event_distribution.odin','src/sim/records/recovery_refresh.odin','tools/check_parent_event_distribution/main.odin','tools/penalty_oracle/parent_event_distribution.c','tools/penalty_oracle/parent_event_distribution_relocations.inc','tools/penalty_oracle/run_parent_event_distribution.py','research/functions/parent-event-distribution-static.json','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_parent_event_registered.py','tools/penalty_oracle/run_notify_reaction_club.py']
    for mode,r in reports:
        r['sources_sha256']={s:digest(ROOT/s) for s in sources};(ROOT/f'research/experiments/parent-event-distribution-{mode}-result.json').write_text(json.dumps(r,indent=2)+'\n');print(json.dumps({k:v for k,v in r.items() if k not in ['sources_sha256','scenarios','initial_positions','staff_indices','audit']},indent=2))
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_distribution.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
if __name__=='__main__':main()
