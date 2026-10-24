#!/usr/bin/env python3
"""Full original006CB780, actual role/angle/distance helpers and native returns."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_cover.c','-o','build/action_target_cover_oracle.exe']);run([ODIN,'build','tools/check_action_target_cover','-out:build/check_action_target_cover'])
 paths=[ROOT/f'build/action-target-cover-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_cover_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert len(raw)==12+6144*842 and raw==paths[1].read_bytes();checker=ROOT/'build/check_action_target_cover';out,_=run([str(checker),str(paths[0])]);counts=Counter();samples={}
 for k in range(6144):
  b=raw[12+k*842:12+(k+1)*842];pc=struct.unpack_from('<I',b,4)[0];threshold,value,hit,roles,distances=struct.unpack_from('<5I',b,822);counts[f'PC{pc}']+=1;counts[f'value{value}']+=1;counts['threshold_calls']+=hit;counts['role_calls']+=roles;counts['distance_calls']+=distances;samples.setdefault((pc,value,hit),k)
 tests=[12+k*842+offset for k in samples.values()for offset in [822,826,830,834,838]];bad=ROOT/'build/action-target-cover-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink();sources=['tools/penalty_oracle/run_action_target_cover.py','tools/penalty_oracle/action_target_cover.c','tools/penalty_oracle/action_target_cover_relocations.inc','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/check_action_target_cover/main.odin','src/sim/geometry/action_target_cover.odin','src/sim/geometry/angle_gate.odin','src/sim/geometry/distance.odin','src/sim/numeric/action_target_factor.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/action_injury_risk.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=6144,mismatches=0,counts=dict(counts),repeat_identical=True,baseline_observed_identical=True,arena_PRNG_CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Full006CB780 and actual subordinate helpers, source present, side0/1 and reached pitch coordinates0..8/0..11.','Raw runtime goal angle word and role tables supplied as inputs. Player context pointers either same match orNULL.','Not full selector, winner or action.'])
 (ROOT/'research/experiments/action-target-cover-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
