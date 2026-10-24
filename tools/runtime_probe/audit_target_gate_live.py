#!/usr/bin/env python3
"""Audit bounded gate trace, replay and falsified fields after clean detach."""
import json,struct,subprocess
from pathlib import Path
from collections import Counter
from run import ROOT,TARGET,digest,run
ODIN="/opt/homebrew/bin/odin"

def main():
 trace=ROOT/'build/trace-target-gate-live.jsonl';events=[json.loads(line)for line in trace.read_text().splitlines()];end=events[-1]
 assert end['event']=='finished'and end['restored']==5 and end['detached']and end['error']==0
 raw_path=Path(str(trace)+'.cases.bin');table=Path(str(trace)+'.table.bin');raw=raw_path.read_bytes();assert struct.unpack_from('<3I',raw)==(0x31475441,32,68)and len(raw)==2188
 run([ODIN,'build','tools/check_target_gate_live','-out:build/check_target_gate_live']);checker=ROOT/'build/check_target_gate_live';out=run([str(checker),str(raw_path),str(table)]);again=run([str(checker),str(raw_path),str(table)]);assert out==again
 counts=Counter();samples={}
 for k in range(32):
  b=raw[12+k*68:12+(k+1)*68];pc,base,accepted=struct.unpack_from('<I',b,4)[0],struct.unpack_from('<i',b,16)[0],struct.unpack_from('<I',b,64)[0];counts[f'PC{pc}']+=1;counts[f'base{base}']+=1;counts['accepted'if accepted else'rejected']+=1;counts['zero_bounds']+=struct.unpack_from('<i',b,56)[0]==0;counts['refills']+=struct.unpack_from('<I',b,32)[0]==50999;samples.setdefault((base,accepted),k)
 bad=ROOT/'build/target-gate-live-mutated.bin';bad.write_bytes(raw);tests=[12+k*68+off for k in samples.values()for off in [40,44,48,52,56,60,64]]
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
 sources=['tools/runtime_probe/audit_target_gate_live.py','tools/runtime_probe/trace_target_gate.c','tools/runtime_probe/target_gate_live_capture.inc','tools/check_target_gate_live/main.odin','src/sim/geometry/action_target_gate.odin','src/sim/numeric/action_target_gate.odin','src/sim/numeric/action_target_factor.odin','src/sim/numeric/shot_binary.odin','src/sim/random/stream.odin','src/sim/random/traced.odin']
 report=dict(date='2026-10-24',pid=316,tid=320,verified_module=r'Y:\Side Projects\cm-01-02\build\runtime-game\cm0102.exe',target_sha256=TARGET,cases=32,mismatches=0,counts=dict(counts),cleanup=end,repeat_replay_identical=True,mutations_detected=len(tests),checker_output=out,trace_sha256=digest(trace),corpus_sha256=digest(raw_path),table_sha256=digest(table),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Live shared branch006C8D8F for kinds15/16/103; enclosing action kind not captured. Not full winner selection or downstream action.','Base3,zero bounds and table refill absent in this live sample; present in controlled native cases.','Five global software breakpoints; common rejection point also hit outside active block and is ignored then. All five restored before detach.'])
 (ROOT/'research/experiments/target-gate-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
