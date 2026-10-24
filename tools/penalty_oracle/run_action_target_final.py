#!/usr/bin/env python3
"""Original candidate action classification and rejection, with actual PRNG."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_final.c','-o','build/action_target_final_oracle.exe'])
 paths=[ROOT/f'build/action-target-final-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_final_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+24576*820
 run([ODIN,'build','tools/check_action_target_final','-out:build/check_action_target_final'])
 checker=ROOT/'build/check_action_target_final';table=ROOT/'build/random-table.bin';output,_=run([str(checker),str(paths[0]),str(table)]);bad=ROOT/'build/action-target-final-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*820+off for k in [0,1,15,93,300,1000,5000,24575]for off in [478,482,486,490,492,493,494,816]]
 import struct
 for site in [0x70d789,0x70d79c,0x70d89f,0x70d909,0x70da05,0x70da48,0x70da8b,0x70db63,0x70db92,0x70dbef,0x70dc8a,0x70dcdb,0x70dd24]:
  pos=next(12+k*820+496+j*40 for k in range(24576)for j in range(struct.unpack_from('<I',raw,12+k*820+816)[0])if struct.unpack_from('<I',raw,12+k*820+496+j*40)[0]==site)
  tests.extend(pos+off for off in range(0,40,4))
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_target_final.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_final.py','tools/check_action_target_final/main.odin','src/sim/geometry/action_target_final.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=24576,mismatches=0,repeat_identical=True,baseline_observed_identical=True,arena_CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,entry='0070D690',exits=['normal RET12 paths'],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Normal return paths for17 supported commands, PC24/53/64, actual role helper, ordered RNG, command and two byte outputs.','Pitch coordinates, angle0..359, runtime distance-table value explicit; carrier NULL only for commands21/37. Unsupported diagnostic/fatal branches excluded.','No full selector or match equivalence.'])
 (ROOT/'research/experiments/action-target-final-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
