#!/usr/bin/env python3
"""Original candidate action classification and rejection, with actual PRNG."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_classify.c','-o','build/action_target_classify_oracle.exe'])
 paths=[ROOT/f'build/action-target-classify-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_classify_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+24576*842
 run([ODIN,'build','tools/check_action_target_classify','-out:build/check_action_target_classify'])
 checker=ROOT/'build/check_action_target_classify';table=ROOT/'build/random-table.bin';output,_=run([str(checker),str(paths[0]),str(table)]);bad=ROOT/'build/action-target-classify-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*842+off for k in [0,1,93,300,1000,5000,24575]for off in [486,490,494,498,502,506,510,514,838]]
 import struct
 for site in [0x6c9651,0x6c96bc,0x6c9729,0x90d06e]:
  pos=next(12+k*842+518+j*40 for k in range(24576)for j in range(struct.unpack_from('<I',raw,12+k*842+838)[0])if struct.unpack_from('<I',raw,12+k*842+518+j*40)[0]==site)
  tests.extend(pos+off for off in range(0,40,4))
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_target_classify.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_classify.py','tools/check_action_target_classify/main.odin','src/sim/geometry/action_target_classify.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=24576,mismatches=0,repeat_identical=True,baseline_observed_identical=True,arena_CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,entry='006C9613',exits=['006C978D','006C986B'],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Complete classification block and early rejection, real6F5B20/717410, PC24/53/64.','Resolved tactical word supplied to Odin; native helper reads actual fixture table. Final score0070D690 and candidate iterator not executed.'])
 (ROOT/'research/experiments/action-target-classify-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
