#!/usr/bin/env python3
"""Validate complete 006BB950 -> 00716450 at the actual action multiplier."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=12288;ROW=384
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/decision_execution.py'])
 exe=ROOT/'build/action_side_adjust_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_side_adjust.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/'build'/f'action-side-adjust-{label}.bin' for label in ['original','repeat']]
 for p in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+N*ROW
 run([ODIN,'build','tools/check_action_side_adjust','-out:build/check_action_side_adjust']);checker=ROOT/'build/check_action_side_adjust';output,_=run([str(checker),str(paths[0])]);print(output,flush=True)
 calls=changed=lower=upper=negative_zero=0;selected=None;changed_case=None;controls=set()
 for k in range(N):
  b=raw[12+k*ROW:12+(k+1)*ROW];side=struct.unpack_from('<I',b,8)[0];mask=struct.unpack_from('<I',b,12+4*side)[0];controls.add((struct.unpack_from('<I',b,4)[0],side));calls+=struct.unpack_from('<I',b,380)[0]
  for i in range(40):
   a,z=struct.unpack_from('<I',b,20+4*i)[0],struct.unpack_from('<I',b,220+4*i)[0]
   if z!=a:changed+=1;changed_case=(k,i) if changed_case is None else changed_case
   if i//20!=side or not mask&(1<<(i%20)):assert z==a;continue
   selected=(k,i) if selected is None else selected
   staff=struct.unpack_from('<b',b,180+i)[0];minimum=(25-staff)*2
   if z==struct.unpack('<I',struct.pack('<f',float(min(minimum,100))))[0]:lower+=1
   if z==0x42c80000:upper+=1
   if z==0x80000000:negative_zero+=1
 assert len(controls)==6 and calls>0 and changed>0 and negative_zero>0
 k,i=changed_case;s=12+k*ROW;tests=[('precision',s+4),('side',s+8),('presence',s+12+(i//20)*4),('input',s+20+i*4),('output',s+220+i*4),('helper_calls',s+380)]
 bad=ROOT/'build/action-side-adjust-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,off in tests:
  # Input bits must change the outcome; force out-of-domain instead of a silent ULP.
  patch=bytes([raw[off]^1]);old=raw[off:off+1]
  if name=='input':patch=struct.pack('<I',0x7fc00000);old=raw[off:off+4]
  if name=='presence':
   off=s+12+(i//20)*4+(i%20)//8;old=raw[off:off+1];patch=bytes([raw[off]^(1<<((i%20)%8))])
  with bad.open('r+b') as f:f.seek(off);f.write(patch)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
  with bad.open('r+b') as f:f.seek(off);f.write(old)
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['src/sim/geometry/action_side_adjust.odin','src/sim/numeric/dyadic.odin','tools/penalty_oracle/action_side_adjust.c','tools/penalty_oracle/run_action_side_adjust.py','tools/penalty_oracle/main.c','tools/check_action_side_adjust/main.odin','research/functions/decision-execution-static.json','tools/choice_audit/decision_execution.py']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,scope='Complete 006BB950 side loop and original 00716450, factor 0x40100000 (2.25) used at 0070ED04',cases=N,field_comparisons=N*40,helper_calls=calls,changed_fields=changed,lower_cap_results=lower,upper_cap_results=upper,negative_zero_results=negative_zero,precision=[24,53,64],sides=[0,1],mismatches=0,baseline_observed_identical=True,repeat_identical=True,only_field1a2_written=True,x87_control_top_preserved=True,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Actual caller multiplier 2.25 only; generic helper multipliers not ported.','Present selected records require finite zero or absolute field1a2 2^-16..5000; signed record5d spans all 256 byte values.','No NaN, infinity, subnormal, general FP status or intermediate store-event equivalence claimed.','Constructed original-code corpus, not full 0070EC80 or live action execution.'])
 (ROOT/'research/experiments/action-side-adjust-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','checker_output')}))
if __name__=='__main__':main()
