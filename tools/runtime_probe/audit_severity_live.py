#!/usr/bin/env python3
"""Replay bounded real006F56C0 captures, including full player image and PRNG."""
import json,struct,subprocess,sys
from datetime import datetime,timezone
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,ODIN,TARGET,digest,run

def main():
 trace=Path(sys.argv[1])if len(sys.argv)>1 else ROOT/'build/trace-severity-live.jsonl'
 records=[json.loads(s)for s in trace.read_text().splitlines()];end=records[-1]
 assert end['event']=='finished'and end['error']==0 and end['restored']==13 and end['detached']
 binary=Path(str(trace)+'.cases.bin');raw=binary.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x324c5653 and 0<count<=32 and size==484 and len(raw)==12+count*size
 run([ODIN,'build','tools/check_severity_live','-out:build/check_severity_live'])
 checker=ROOT/'build/check_severity_live';output,_=run([str(checker),str(binary),str(trace)+'.table.bin'])
 tests=[12+k*size+off for k in [0,count//2,count-1]for off in [44,56,64,72,80]]
 bad=ROOT/'build/severity-live-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  r=subprocess.run([str(checker),str(bad),str(trace)+'.table.bin'],capture_output=True);assert r.returncode==3,(pos,r.stdout,r.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink()
 sources=['tools/runtime_probe/audit_severity_live.py','tools/runtime_probe/trace_severity.c','tools/runtime_probe/severity_live_capture.inc','tools/check_severity_live/main.odin','src/sim/geometry/action_severity.odin']
 assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=count,mismatches=0,RNG_calls=sum(struct.unpack_from('<I',raw,12+k*size+80)[0]for k in range(count)),cleanup=end,checker_output=output,raw_second_argument_words=sorted({struct.unpack_from('<I',raw,12+k*size+16)[0]for k in range(count)}),first_null_cases=sum(struct.unpack_from('<I',raw,12+k*size+12)[0]==0 for k in range(count)),second_null_cases=sum(struct.unpack_from('<I',raw,12+k*size+20)[0]==0 for k in range(count)),precisions=sorted({struct.unpack_from('<I',raw,12+k*size+4)[0]for k in range(count)}),mutations_detected=len(tests),trace_sha256=digest(trace),corpus_sha256=digest(binary),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Real006CFE10 prefix only; no recovery/event effects or full match equivalence.','No additional rare branch coverage beyond the listed observed commands/precision.'])
 (ROOT/'research/experiments/severity-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
