#!/usr/bin/env python3
"""Repeat goal-distance/facing/combined predicate and compare complete outputs."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/goal_predicate_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/goal_predicate.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/goal-predicate-original.bin';repeat=ROOT/'build/goal-predicate-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_goal_predicate','-o:speed','-out:build/check_goal_predicate']);checker=ROOT/'build/check_goal_predicate';output,_=run([str(checker),str(original)]);print(output.strip())
    raw=original.read_bytes();assert struct.unpack_from('<III',raw)==(0x314c4f47,98304,265);rows=[raw[12+i*265:12+(i+1)*265] for i in range(98304)];mutations={};bad=ROOT/'build/goal-predicate-mutated.bin'
    observed=next(i for i,b in enumerate(rows) if b[260])
    def mutate(name,index,offset):
        changed=bytearray(raw);changed[12+index*265+offset]^=1;bad.write_bytes(changed);r=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert r.returncode==3 and f'case={index} ' in r.stderr,(name,r.stderr);mutations[name]=True
    for name,at in [('distance',254),('facing',258),('combined',259),('threshold_called',260),('threshold_bits',261)]:mutate(name,observed,at)
    mutate('blocked_count',observed,245)
    chosen=next(i for i,b in enumerate(rows) if not b[258] and struct.unpack_from('<h',b,246)[0]-struct.unpack_from('<h',b,248)[0]==75 and b[248]%2==0)
    mutate('selected_angle_word',chosen,248)
    sensitive=sum(len({rows[pc*32768+i][254:] for pc in range(3)})>1 for i in range(32768))
    sources=['src/sim/geometry/goal_predicate.odin','src/sim/geometry/angle_gate.odin','src/sim/geometry/distance.odin','src/sim/geometry/position_predicates.odin','src/sim/geometry/role_cache_step.odin','tools/check_goal_predicate/main.odin','tools/penalty_oracle/goal_predicate.c','tools/penalty_oracle/run_goal_predicate.py','tools/penalty_oracle/main.c','research/functions/choice-dependencies-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,functions=['006FA1E0','006F4650','006CB780'],original_dependency_closure=['0070DFA0','006F9F90 mode 0/null output','00717410','006C38C0','006F09B0'],cases=98304,function_outputs=294912,observed_threshold_tags_and_bits=196608,mismatches=0,repeat_identical=True,precisions=[24,53,64],precision_sensitive_outputs=sensitive,combined_results={str(v):sum(b[259]==v for b in rows) for v in (0,1,2)},observed_thresholds=sum(b[260] for b in rows),mutations_detected=mutations,whole_match_tactics_unchanged=True,rng_globals_unchanged=True,x87_cw_top_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Pitch coordinates, side 0/1, roster pointers null/current match only.','Selected runtime angle-table word is supplied explicitly, no angle-table initialization port.','Other 006F9F90 modes/output branches are excluded here by literal arguments; full gate has its own report.','Predicate returns AL=0/1/2, not a fabricated boolean.','Threshold stored as f32 after each addition; domain proof and three-PC original comparison justify f32 port arithmetic.','No complete 006C6A30 or live-match equality.'])
    assert all(report['combined_results'].values()) and report['observed_thresholds'];(ROOT/'research/experiments/goal-predicate-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
