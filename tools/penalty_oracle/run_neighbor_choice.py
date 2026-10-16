#!/usr/bin/env python3
"""Repeat the complete flags-0 neighbor choice; verify actual f80 scores and RNG."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run
TABLE_SHA='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
def fixed80(b):
    mantissa,word=struct.unpack('<QH',b);exponent=word&0x7fff
    if exponent==0 and mantissa==0:return 0
    assert exponent not in (0,32767)
    shift=exponent-16383-63+48
    if shift<0:assert mantissa&((1<<(-shift))-1)==0
    value=mantissa<<shift if shift>=0 else mantissa>>(-shift)
    return -value if word&0x8000 else value
def fixed32(bits):
    if bits&0x7fffffff==0:return 0
    exponent=(bits>>23)&255;mantissa=(bits&0x7fffff)|0x800000;shift=exponent-127-23+48
    value=mantissa<<shift if shift>=0 else mantissa>>(-shift)
    return -value if bits>>31 else value

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    table=ROOT/'build/random-table.bin';assert digest(table)==TABLE_SHA
    exe=ROOT/'build/neighbor_choice_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/neighbor_choice.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/neighbor-choice-original.bin';repeat=ROOT/'build/neighbor-choice-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_neighbor_choice','-o:speed','-out:build/check_neighbor_choice']);checker=ROOT/'build/check_neighbor_choice';output,_=run([str(checker),str(original),str(table)]);print(output.strip())
    raw=original.read_bytes();assert struct.unpack_from('<III',raw)==(0x3142484e,12288,3144);rows=[raw[12+i*3144:12+(i+1)*3144] for i in range(12288)];out=2897;mutations={};bad=ROOT/'build/neighbor-choice-mutated.bin'
    def check(name,index,changed):
        bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3 and f'case={index} ' in p.stderr,(name,p.stderr);mutations[name]=True
    def mutate(name,index,offset,mask=1):
        changed=bytearray(raw);changed[12+index*3144+offset]^=mask;check(name,index,changed)
    event_case=next(i for i,b in enumerate(rows) if struct.unpack_from('<I',b,out+87)[0]>=2)
    draw_case=next(i for i,b in enumerate(rows) if struct.unpack_from('<I',b,out+3)[0])
    for name,index,offset,mask in [('accepted',0,out,1),('out_x',0,out+1,1),('out_y',0,out+2,1),('rng_after',0,out+235,1),('event_count',event_case,out+87,1),('score_sign',event_case,out+91+11,128),('best_before_f32',event_case,out+91+12,1),('draw_count',draw_case,out+3,1),('draw_bound',draw_case,out+7+8,1),('draw_result',draw_case,out+7+12,1),('draw_before',draw_case,out+7+16,1),('draw_after',draw_case,out+7+28,1)]:mutate(name,index,offset,mask)
    changed=bytearray(raw);start=12+event_case*3144+out+91;changed[start:start+16],changed[start+16:start+32]=changed[start+16:start+32],changed[start:start+16];check('event_order',event_case,changed)
    chosen=None
    for i,b in enumerate(rows):
        subject=b[2876];side=b[2592+subject*6+1];other=1-side
        for k in range(struct.unpack_from('<I',b,out+87)[0]):
            x,y=b[out+91+k*16:out+93+k*16];cell=(other*108+y+x*12)*12;count=int.from_bytes(b[cell:cell+1],'little',signed=True)
            for ident in b[cell+1:cell+1+max(0,count)]:
                p=2592+ident*6
                if b[p]<128 and b[p+4] in (0,1):chosen=(i,p+4);break
            if chosen:break
        if chosen:break
    assert chosen;mutate('signed_busy_eligibility',*chosen,2)
    sensitive=sum(len({rows[pc*4096+i][out:] for pc in range(3)})>1 for i in range(4096));selected_sensitive=sum(len({rows[pc*4096+i][out:out+3] for pc in range(3)})>1 for i in range(4096));numeric_sensitive=sum(len({rows[pc*4096+i][out+91:out+235] for pc in range(3)})>1 and len({rows[pc*4096+i][out+3:out+87] for pc in range(3)})==1 for i in range(4096))
    events=ties=0;draws=accepted=early=no_choice=0;callsites={}
    for b in rows:
        o=b[out:];draw_count=struct.unpack_from('<I',o,3)[0];event_count=struct.unpack_from('<I',o,87)[0];draws+=draw_count;events+=event_count;accepted+=o[0]
        if b[2877]==0 and b[2878]==0:
            early+=1;assert o[0]==0 and o[1:3]==b[2879:2881] and draw_count==event_count==0
        elif not o[0]:no_choice+=1;assert o[1:3]==b'\xff\xff'
        for k in range(draw_count):
            site=struct.unpack_from('<I',o,7+k*40)[0];assert struct.unpack_from('<i',o,15+k*40)[0]==6;callsites[f'{site:08X}']=callsites.get(f'{site:08X}',0)+1
        for k in range(event_count):
            e=o[91+k*16:107+k*16];ties+=fixed80(e[2:12])==fixed32(struct.unpack_from('<I',e,12)[0])
    sources=['src/sim/geometry/neighbor_choice.odin','src/sim/numeric/neighbor_score.odin','src/sim/numeric/dyadic.odin','src/sim/geometry/distance.odin','src/sim/geometry/role_cache_step.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_neighbor_choice/main.odin','tools/penalty_oracle/neighbor_choice.c','tools/penalty_oracle/neighbor_relocations.inc','tools/penalty_oracle/run_neighbor_choice.py','tools/penalty_oracle/main.c','research/functions/neighbor-choice-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='006BCE80',caller_flags=0,original_closure=['00714D30','00717410','006C38C0','006F09B0','0090CFC0','009469FA'],cases=12288,mismatches=0,repeat_identical=True,precisions=[24,53,64],actual_rng_calls=draws,callsites=callsites,actual_f80_scores=events,observed_equal_score_ties=ties,precision_sensitive_inputs=sensitive,selected_output_precision_sensitive_inputs=selected_sensitive,score_precision_sensitive_inputs_same_rng=numeric_sensitive,accepted=accepted,early_unchanged_outputs=early,completed_no_choice=no_choice,mutations_detected=mutations,whole_match_tactics_unchanged=True,x87_cw_top_preserved=True,table_sha256=digest(table),corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Full reachable flags-0 path only, justified by literal 006C6A30 call; other flags excluded.','Subject and used nearest-distance coordinates restricted to pitch; candidate pointers null/current-match, cell capacity 11.','Distinct nonaliasing output byte pointers; high EAX bits not part of the contract.','Cell/roster fixtures need not satisfy a game-maintained spatial-index invariant.','No complete candidate selection or live match equality.'])
    assert draws and events and ties and sensitive and selected_sensitive and numeric_sensitive and early and no_choice;assert set(callsites)=={'006BCEEC','006BCEF5'}
    (ROOT/'research/experiments/neighbor-choice-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
