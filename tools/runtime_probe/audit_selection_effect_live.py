#!/usr/bin/env python3
"""Replay bounded real006F56C0 captures, including full player image and PRNG."""
import json,struct,subprocess,sys
from datetime import datetime,timezone
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,ODIN,TARGET,digest,run

def main():
 trace=Path(sys.argv[1])if len(sys.argv)>1 else ROOT/'build/trace-selection-effect-live.jsonl'
 records=[json.loads(s)for s in trace.read_text().splitlines()];end=records[-1]
 assert end['event']=='finished'and end['error']==0 and end['restored']==3 and end['detached']
 binary=Path(str(trace)+'.cases.bin');raw=binary.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x314c4553 and 0<count<=32 and size==944 and len(raw)==12+count*size
 run([ODIN,'build','tools/check_selection_effect_live','-out:build/check_selection_effect_live'])
 checker=ROOT/'build/check_selection_effect_live';output,_=run([str(checker),str(binary)])
 tests=[12+k*size+off for k in [0,count//2,count-1]for off in [24,40,498+0x4d,498+0x27]]
 bad=ROOT/'build/selection-effect-live-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  r=subprocess.run([str(checker),str(bad)],capture_output=True);assert r.returncode==3,(pos,r.stdout,r.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink()
 sources=['tools/runtime_probe/audit_selection_effect_live.py','tools/runtime_probe/trace_selection_effect.c','tools/runtime_probe/selection_effect_live_capture.inc','tools/check_selection_effect_live/main.odin','src/sim/numeric/action_selection_effect.odin']
 assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=count,mismatches=0,RNG_calls=0,cleanup=end,checker_output=output,commands=sorted({struct.unpack_from('<i',raw,12+k*size+20)[0]for k in range(count)}),precisions=sorted({struct.unpack_from('<I',raw,12+k*size+4)[0]for k in range(count)}),mutations_detected=len(tests),trace_sha256=digest(trace),corpus_sha256=digest(binary),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Real helper calls only; not full selector or full match equivalence.','No additional rare branch coverage beyond the listed observed commands/precision.'])
 (ROOT/'research/experiments/selection-effect-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
