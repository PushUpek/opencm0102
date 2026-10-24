#!/usr/bin/env python3
"""Original strict signed16 winner reduction over ordered final scores."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_winner.c','-o','build/action_target_winner_oracle.exe'])
 paths=[ROOT/f'build/action-target-winner-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_winner_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+1024*784
 run([ODIN,'build','tools/check_action_target_winner','-out:build/check_action_target_winner'])
 checker=ROOT/'build/check_action_target_winner';output,_=run([str(checker),str(paths[0])]);bad=ROOT/'build/action-target-winner-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*784+16+j*24+off for k in [0,1,127,1023]for j in [0,1,3,4,8,15,31]for off in [12,16,20]]
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_target_winner.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_winner.py','tools/check_action_target_winner/main.odin','src/sim/geometry/action_target_winner.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,sequences=1024,steps=32768,mismatches=0,repeat_identical=True,CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,entry='006C983C',exit='006C986B',corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Actual original strict signed16 reduction only,32 ordered supplied final scores per sequence.','Eligibility,actual candidate iterator and final-score helper0070D690 are not executed. This does not complete full target selection or full match equivalence.'])
 (ROOT/'research/experiments/action-target-winner-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
