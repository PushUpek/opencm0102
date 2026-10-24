#!/usr/bin/env python3
"""Original candidate action classification and rejection, with actual PRNG."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_tail.c','-o','build/action_target_tail_oracle.exe'])
 paths=[ROOT/f'build/action-target-tail-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_tail_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+24576*1854
 run([ODIN,'build','tools/check_action_target_tail','-out:build/check_action_target_tail'])
 checker=ROOT/'build/check_action_target_tail';table=ROOT/'build/random-table.bin';output,_=run([str(checker),str(paths[0]),str(table)]);bad=ROOT/'build/action-target-tail-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*1854+off for k in [0,1,93,300,1000,5000,24575]for off in [486,490,494,498,1798,1830,1834,1838,1842,1846,1850]]
 import struct
 sites=set()
 for k in range(24576):
  for j in range(struct.unpack_from('<I',raw,12+k*1854+1798)[0]):
   pos=12+k*1854+518+j*40;site=struct.unpack_from('<I',raw,pos)[0]
   if site not in sites:sites.add(site);tests.extend(pos+off for off in range(0,40,4))
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_target_tail.c','tools/penalty_oracle/action_target_tail_support.inc','src/sim/geometry/action_target_classify.odin','src/sim/geometry/action_target_final.odin','src/sim/geometry/action_target_winner.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_tail.py','tools/check_action_target_tail/main.odin','src/sim/geometry/action_target_tail.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=24576,mismatches=0,repeat_identical=True,baseline_observed_identical=True,arena_CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,entry='006C9613',exits=['006C986B'],RNG_sites=sorted(hex(x)for x in sites),corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Continuous classification, actual0070D690, subsequent conditional RNG, eligibility and original strict winner stores. PC24/53/64.','Single candidate per fixture, finite normal helper domain, explicit runtime distance value. No actual candidate loop, factor/admission prefix or full selector.'])
 (ROOT/'research/experiments/action-target-tail-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
