#!/usr/bin/env python3
"""Replay frozen live action inputs twice, mutation checks, cleanup and scope."""
import json,struct,subprocess
from collections import Counter
from pathlib import Path
from run import ROOT,digest,run
ODIN='/opt/homebrew/bin/odin'
def main():
 trace=ROOT/'build/trace-action-random-second-half.jsonl';raw_path=Path(str(trace)+'.cases.bin');table=Path(str(trace)+'.table.bin')
 rows=[json.loads(l)for l in trace.read_text().splitlines()];end=rows[-1];assert end['restored']==9 and end['detached']and end['error']==0
 raw=raw_path.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x33525041 and 1<=count<=64 and size==832 and len(raw)==12+count*832
 run([ODIN,'build','tools/check_action_random_extended_live','-out:build/check_action_random_extended_live']);checker=ROOT/'build/check_action_random_extended_live'
 outputs=[run([str(checker),str(raw_path),str(table)])for _ in range(2)];assert outputs[0]==outputs[1]
 counts=Counter();tested=[]
 for k in range(count):
  start=12+k*832;b=raw[start:start+832];counts['accepted']+=struct.unpack_from('<I',b,424)[0];counts['side_helper_calls']+=struct.unpack_from('<I',b,420)[0]
  tested += [start+off for off in [44,58,260,420,424,428,820]]
  if struct.unpack_from("<I",b,424)[0]:tested += [start+off for off in [432,436,440,444+0x20]]
  for j in range(struct.unpack_from('<I',b,820)[0]):
   off=start+500+j*40;site,depth,bound,result=struct.unpack_from('<2I2i',raw,off);counts[f'{site:08x}']+=1;counts['nested']+=depth>0;counts['negative']+=bound<0;counts['zero']+=bound==0
   tested += [off+x for x in [0,4,8,12,16,28]]
 bad=ROOT/'build/action-random-second-half-mutated.bin';bad.write_bytes(raw)
 for off in tested:
  with bad.open('r+b')as f:f.seek(off);f.write(bytes([raw[off]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True)
  assert p.returncode==3,(off,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(off);f.write(raw[off:off+1])
 bad.unlink()
 sources=['tools/runtime_probe/audit_action_random_extended_live.py','tools/runtime_probe/trace_action_random_extended.c','tools/runtime_probe/action_live_capture.inc','tools/check_action_random_extended_live/main.odin','src/sim/geometry/action_random.odin','src/sim/geometry/action_prefix.odin','src/sim/random/stream.odin','src/sim/random/traced.odin']
 report=dict(target_sha256=digest(ROOT/'game/cm0102.exe'),cases=count,mismatches=0,replay_repeat_identical=True,counts=dict(counts),mutations_detected=len(tested),checker_output=outputs[0],cleanup=end,corpus_sha256=digest(raw_path),table_sha256=digest(table),trace_sha256=digest(trace),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Live action entry0070EC80 to0070ED5F only; no full dispatcher/live continuous match comparison.','Coverage is reported from actual samples; unobserved side-adjust, rejection or nested paths remain live gaps.','Only initialized frame bytes and low byteEBX compared; arbitrary inherited highEBX and scratch registers are not fabricated.','Software breakpoints alter timing; reads at held debug events do not prove all-process atomicity between events.'])
 (ROOT/'research/experiments/action-random-second-half-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
if __name__=='__main__':main()
