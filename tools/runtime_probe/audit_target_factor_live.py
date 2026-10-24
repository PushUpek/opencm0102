#!/usr/bin/env python3
"""Replay actual candidate factors and verify cleanup, precision, RNG and mutations."""
import json,struct,subprocess
from collections import Counter
from pathlib import Path
from run import ROOT,digest,run

def main():
 trace=ROOT/'build/trace-target-factor-live.jsonl';raw_path=Path(str(trace)+'.cases.bin');table=Path(str(trace)+'.table.bin');end=json.loads(trace.read_text().splitlines()[-1]);assert end['restored']==7 and end['detached']and end['error']==0
 raw=raw_path.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x32465441 and 1<=count<=32 and size==1288 and len(raw)==12+count*size
 run(['/opt/homebrew/bin/odin','build','tools/check_target_factor_live','-out:build/check_target_factor_live']);checker=ROOT/'build/check_target_factor_live';outputs=[run([str(checker),str(raw_path),str(table)])for _ in range(2)];assert outputs[0]==outputs[1]
 counts=Counter();sites={};sources=set();tests=[]
 for k in range(count):
  start=12+k*size;b=raw[start:start+size];counts['PC'+str(struct.unpack_from('<I',b,4)[0])]+=1;counts['phase'+str(struct.unpack_from('<b',b,902)[0])]+=1;counts['flags_calls']+=struct.unpack_from('<I',b,956)[0];counts['clamped']+=struct.unpack_from('<I',b,944)[0]==0x3d4ccccd;sources.add(struct.unpack_from('<I',b,1284)[0])
  if k in {0,count//2,count-1}:tests.extend(start+off for off in [932,936,940,944,948,952,956,1280])
  for j in range(struct.unpack_from('<I',b,1280)[0]):
   off=start+960+j*40;site,depth,bound,value=struct.unpack_from('<2I2i',raw,off);counts[f'{site:08x}']+=1;counts['negative']+=bound<0;counts['zero']+=bound==0;sites.setdefault(site,off)
 for off in sites.values():tests.extend(off+j for j in range(0,40,4))
 bad=ROOT/'build/target-factor-live-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink()
 files=['tools/runtime_probe/audit_target_factor_live.py','tools/runtime_probe/trace_target_factor.c','tools/runtime_probe/target_factor_live_capture.inc','tools/check_target_factor_live/main.odin','src/sim/geometry/action_target_factor.odin','src/sim/numeric/action_target_factor.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/action_injury_risk.odin','src/sim/geometry/distance.odin','src/sim/random/stream.odin','src/sim/random/traced.odin']
 report=dict(date='2026-10-24',cases=count,mismatches=0,repeat_identical=True,target_sha256=digest(ROOT/'game/cm0102.exe'),corpus_sha256=digest(raw_path),table_sha256=digest(table),trace_sha256=digest(trace),cleanup=end,counts=dict(counts),distinct_sources=len(sources),mutations_detected=len(tests),checker_output=outputs[0],sources_sha256={p:digest(ROOT/p)for p in files},limitations=['Eligible candidate006C8964..006C8B3C only; no full helper winner, dispatcher or match replay.','Source pointers and raw relationship pointers preserved; selected flags/role-table bytes are read at the held start event.','Global RNG/flags breakpoints armed only inside a captured factor; breakpoint timing and concurrent state outside held events remain outside equivalence claims.'])
 (ROOT/'research/experiments/target-factor-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
if __name__=='__main__':main()
