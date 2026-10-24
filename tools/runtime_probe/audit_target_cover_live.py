#!/usr/bin/env python3
"""Replay original006CB780 returns, thresholds, helper counts and unchanged PRNG."""
import json,struct,subprocess
from pathlib import Path
from collections import Counter
from run import ROOT,TARGET,digest,run
ODIN='/opt/homebrew/bin/odin'

def main():
 trace=ROOT/'build/trace-target-cover-live.jsonl';events=[json.loads(s)for s in trace.read_text().splitlines()];end=events[-1];assert end['event']=='finished'and end['restored']==7 and end['detached']and end['error']==0
 raw_path=Path(str(trace)+'.cases.bin');raw=raw_path.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x32544341 and 1<=count<=32 and size==870 and len(raw)==12+count*size
 run([ODIN,'build','tools/check_target_cover_live','-out:build/check_target_cover_live']);checker=ROOT/'build/check_target_cover_live';out=run([str(checker),str(raw_path)]);assert out==run([str(checker),str(raw_path)])
 counts=Counter();callers=Counter();samples={}
 for k in range(count):
  b=raw[12+k*size:12+(k+1)*size];pc=struct.unpack_from('<I',b,4)[0];threshold,value,hit,roles,distances=struct.unpack_from('<5I',b,822);counts[f'PC{pc}']+=1;counts[f'value{value}']+=1;counts['threshold_calls']+=hit;counts['role_calls']+=roles;counts['distance_calls']+=distances;callers[f'{struct.unpack_from("<I",b,866)[0]:08X}']+=1;samples.setdefault((pc,value,hit),k)
 tests=[12+k*size+off for k in samples.values()for off in [822,826,830,834,838,842,846,850,854,858,862]];bad=ROOT/'build/target-cover-live-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
 sources=['tools/runtime_probe/audit_target_cover_live.py','tools/runtime_probe/trace_target_cover.c','tools/runtime_probe/target_cover_live_capture.inc','tools/check_target_cover_live/main.odin','src/sim/geometry/action_target_cover.odin','src/sim/geometry/angle_gate.odin','src/sim/geometry/distance.odin','src/sim/numeric/action_target_factor.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/action_injury_risk.odin']
 report=dict(date='2026-10-24',pid=316,tid=320,verified_module=r'Y:\Side Projects\cm-01-02\build\runtime-game\cm0102.exe',target_sha256=TARGET,cases=count,mismatches=0,counts=dict(counts),callers=dict(callers),PRNG_unchanged=True,cleanup=end,repeat_replay_identical=True,mutations_detected=len(tests),checker_output=out,trace_sha256=digest(trace),corpus_sha256=digest(raw_path),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Full helper006CB780, actual source/roster/role tables and selected runtime goal angle, finite pitch domain. Not full winner selection.','Reached player context pointers must beNULL or the observed match. Out-of-domain entries are skipped before activation.','Original epilogue selected by native branch is observed before restoring saved registers; AL return value follows verified exit0/1/2.','Seven breakpoints restored and debugger detached; source PRNG state unchanged per recorded invocation.'])
 (ROOT/'research/experiments/target-cover-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
