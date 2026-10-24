#!/usr/bin/env python3
"""Original strict signed16 winner reduction over ordered final scores."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_iterator.c','-o','build/action_target_iterator_oracle.exe'])
 paths=[ROOT/f'build/action-target-iterator-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_iterator_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+4096*96
 run([ODIN,'build','tools/check_action_target_iterator','-out:build/check_action_target_iterator'])
 checker=ROOT/'build/check_action_target_iterator';output,_=run([str(checker),str(paths[0])]);bad=ROOT/'build/action-target-iterator-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*96+off for k in [0,3,7,15,127,1023,4095]for off in [40,44,48,92]]
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_target_iterator.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_iterator.py','tools/check_action_target_iterator/main.odin','src/sim/geometry/action_target_iterator.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,entry='006C8924',exits=['006C98AB','006C98BC'],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Actual loop control, signed count, candidate order, negative slot/status>=2 skips and NULL diagnostic boundary.','Body after006C8964 replaced by observer that records accepted index and resumes original iteration. No factor/admission/scoring or full selector.'])
 (ROOT/'research/experiments/action-target-iterator-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
