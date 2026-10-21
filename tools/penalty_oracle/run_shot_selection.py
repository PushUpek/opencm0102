#!/usr/bin/env python3
"""Actual shot prefix, including real keeper lookup, facing and ordered RNG."""
import argparse,json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def parse(raw):
    header=struct.unpack_from('<4I',raw);assert header[0]==0x31534843 and header[1] in (1536,10608) and header[2:]==(65536,44)
    pos=16;cases=[]
    for k in range(header[1]):
        start=pos;pos+=40+44;before=pos;pos+=65536;result=pos;values=struct.unpack_from('<11I',raw,pos);pos+=44;after=pos;pos+=65536;draws=pos;pos+=values[10]*44;cases.append(dict(start=start,before=before,result=result,values=values,after=after,draws=draws))
    assert pos==len(raw);return cases

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--base',action='store_true');parser.add_argument('--full',action='store_true');args=parser.parse_args();full=args.full;base=args.base or full;label='shot-score' if full else 'shot-base' if base else 'shot-selection'
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'build/choice_caller_shared.h').write_text((ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0])
    exe=ROOT/('build/'+label+'-oracle.exe');run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation',*(['-DWITH_SHOT_BASE'] if base else []),*(['-DWITH_SHOT_FULL'] if full else []),'-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/shot_selection.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/('build/'+label+'-original.bin');repeat=ROOT/('build/'+label+'-repeat.bin')
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes();cases=parse(raw);run(['/opt/homebrew/bin/odin','build','tools/check_shot_selection','-out:build/check_shot_selection']);checker=ROOT/'build/check_shot_selection';table=ROOT/'build/random-table.bin';check_args=['full'] if full else ['base'] if base else []
    output,_=run([str(checker),str(original),str(table),*check_args]);print(output)
    c=next(c for c in cases if c['values'][10] and (full or c['values'][0]));early=next(c for c in cases if not c['values'][0]);mutations={};bad=ROOT/'build/shot-selection-mutated.bin'
    tests=[('action',c['result']+4),('message',early['result']+8),('score',early['result']+12),('signed_adjustment',c['result']+16),('distance',c['result']+20),('keeper_identity',c['result']+24),('RNG_after',c['result']+28),('keeper_write',c['after']+0xf59e),('other_match_write',c['after']+0x1234),('draw_bound',c['draws']+12),('draw_result',c['draws']+16),('draw_site',c['draws'])]
    if full:tests=[t for t in tests if t[0] not in ('signed_adjustment','distance','keeper_identity')]
    if base:tests += [('shot_word39',c['after']+0x4796+struct.unpack_from('<I',raw,c['start']+8)[0]*446+0x39)]
    mutation_raw=raw
    if full:
        mutation_raw=bytearray(raw[:cases[1536]['start']]);struct.pack_into('<I',mutation_raw,4,1536)
    for name,offset in tests:
        altered=bytearray(mutation_raw);altered[offset]^=1;bad.write_bytes(altered);p=subprocess.run([str(checker),str(bad),str(table),*check_args],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    sites={}
    for c in cases:
        for j in range(c['values'][10]):
            site=struct.unpack_from('<I',raw,c['draws']+44*j)[0];key=f'{site:08X}';sites[key]=sites.get(key,0)+1
    sources=['src/sim/geometry/shot_score.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/shot_corrections.odin','tools/penalty_oracle/shot_score_relocations.inc','src/sim/geometry/shot_base.odin','src/sim/numeric/shot_base.odin','src/sim/numeric/angle_threshold.odin','src/sim/numeric/dyadic.odin','tools/penalty_oracle/shot_base_relocations.inc','src/sim/geometry/shot_selection.odin','src/sim/geometry/keeper_lookup.odin','src/sim/geometry/angle_gate.odin','src/sim/geometry/goal_predicate.odin','tools/check_shot_selection/main.odin','tools/penalty_oracle/shot_selection.c','tools/penalty_oracle/shot_selection_relocations.inc','tools/penalty_oracle/run_shot_selection.py','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','research/functions/shot-score-static.json']
    if full:assert all(sites.get(k,0)>0 for k in ('00701826','0070197F','00701A28','00701BAE','00701F72'))
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='00700BD0',end_exclusive='00701FDF' if full else '00701711' if base else '00701311',cases=len(cases),mismatches=0,repeat_identical=True,baseline_observer_mismatches=0,checker_output=output.strip(),RNG_sites=sites,mutations_detected=mutations,corpus_sha256=digest(original),sources_sha256={s:digest(ROOT/s) for s in sources},limitations=['Synthetic valid roster pointers and pitch coordinates, constructed source actions and signed attributes/shorts.','Complete original helper, no private return boundary; final signed score, action, message and all net match writes compared.' if full else 'Private return at 00701711; includes initial scoring and word39, later geometry/weather/distance corrections remain separate.' if base else 'Private return at 00701311; includes early actual returns, but not subsequent shot scoring.','All original callees are real, no supplied keeper/facing/random answers. Entire arena baseline/observer equality checked; every net match write compared with Odin.','Synthetic full-helper comparison; integer-consumed power corrections checked across all 108 grid positions, not a general port of CRT pow or f80 residue. No live shot trace claimed.' if full else 'No live shot trace or full 00700BD0 equivalence claimed.'])
    (ROOT/('research/experiments/'+label+'-result.json')).write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
