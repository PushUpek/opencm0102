#!/usr/bin/env python3
"""Original normal dispatcher block, full frame and raw x87 arithmetic."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=24576;ROW=2052
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/decision_normal_continuation.py'])
 exe=ROOT/'build/decision_normal_continuation_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_normal_continuation.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\');paths=[ROOT/'build'/f'decision-normal-continuation-{v}.bin' for v in ['original','repeat']]
 for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();run([ODIN,'build','tools/check_decision_normal_continuation','-o:speed','-out:build/check_decision_normal_continuation']);checker=ROOT/'build/check_decision_normal_continuation';output,_=run([str(checker),str(paths[0])]);print(output,flush=True)
 counts=dict(role_calls=0,numeric_calls=0,ratio_frame_changes=0,score14_changes=0,half_adjustments=0,nan_comparisons=0,infinity_comparisons=0);first_numeric=first_ratio=first_half=None;controls=set()
 for k in range(N):
  start=12+k*ROW;b=raw[start:start+ROW];role,numeric=struct.unpack_from('<2I',b,2034);counts['role_calls']+=role;counts['numeric_calls']+=numeric;controls.add((struct.unpack_from('<I',b,4)[0],b[8+0x27]))
  f=struct.unpack_from('<I',b,498+0x18)[0]&0x7fffffff;counts['nan_comparisons']+=f>0x7f800000;counts['infinity_comparisons']+=f==0x7f800000
  for label,at in [('ratio_frame_changes',0x44),('score14_changes',0x14),('half_adjustments',0x10)]:
   if b[498+at:502+at]!=b[1266+at:1270+at]:
    counts[label]+=1
    if at==0x44 and first_ratio is None:first_ratio=start
    if at==0x10 and first_half is None:first_half=start
  if numeric and first_numeric is None:first_numeric=start
 assert len(controls)==6 and all(counts.values()) and all(x is not None for x in [first_numeric,first_ratio,first_half])
 n=first_numeric;a=first_ratio;h=first_half;tests=[('ratio44',a+1266+0x44),('score14',n+1266+0x14),('half10',h+1266+0x10),('full_frame',12+1266+0x24),('role_call',n+2034),('numeric_call',n+2038),('raw_x87',n+2042),('precision',n+4)]
 bad=ROOT/'build/decision-normal-continuation-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,off in tests:
  with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
  with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['src/sim/geometry/decision_normal_continuation.odin','src/sim/numeric/dyadic.odin','tools/penalty_oracle/decision_normal_continuation.c','tools/penalty_oracle/run_decision_normal_continuation.py','tools/penalty_oracle/main.c','tools/check_decision_normal_continuation/main.odin','tools/choice_audit/decision_normal_continuation.py','tools/choice_audit/decision_execution.py','research/functions/decision-execution-static.json']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='00711A87',end_exclusive='00711B1A',cases=N,precision=[24,53,64],sides=[0,1],mismatches=0,counts=counts,baseline_observed_identical=True,repeat_identical=True,arena_preserved=True,nonvolatile_preserved=True,x87_cw_top_preserved=True,RNG_calls=0,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Standalone constructed normal continuation; full normal dispatcher beyond 00711B1A is outside boundary.','Reached source+9D numeric domain: zero or finite absolute 2^-16..5000; ignored NaN +9D inputs are included when flag10A is zero.','Frame+18 comparison includes NaN/signaling NaN and infinities under masked x87; no general status-word equality claim.','Not live or full-match equivalence.'])
 (ROOT/'research/experiments/decision-normal-continuation-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','checker_output')}))
 paths[1].unlink();bad.unlink()
if __name__=='__main__':main()
