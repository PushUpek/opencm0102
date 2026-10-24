#!/usr/bin/env python3
"""Replay bounded real006F56C0 captures, including full player image and PRNG."""
import json,struct,subprocess,sys
from datetime import datetime,timezone
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,ODIN,TARGET,digest,run

def main():
 trace=Path(sys.argv[1])if len(sys.argv)>1 else ROOT/'build/trace-first-risk-live.jsonl'
 records=[json.loads(s)for s in trace.read_text().splitlines()];end=records[-1]
 assert end['event']=='finished'and end['error']==0 and end['restored']==17 and end['detached']
 binary=Path(str(trace)+'.cases.bin');raw=binary.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x314c5246 and 0<count<=32 and size==1322 and len(raw)==12+count*size
 run([ODIN,'build','tools/check_first_risk_live','-out:build/check_first_risk_live'])
 checker=ROOT/'build/check_first_risk_live';output,_=run([str(checker),str(binary),str(trace)+'.table.bin',str(trace)+'.inputs.bin'])
 tests=[12+k*size+off for k in [0,count//2,count-1]for off in [44,56,64,72,80,1239,1286,1306,1310,1314,1318]]
 bad=ROOT/'build/first-risk-live-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  r=subprocess.run([str(checker),str(bad),str(trace)+'.table.bin',str(trace)+'.inputs.bin'],capture_output=True);assert r.returncode==3,(pos,r.stdout,r.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink()
 sources=['tools/runtime_probe/audit_first_risk_live.py','tools/runtime_probe/trace_first_risk.c','tools/runtime_probe/first_risk_live_capture.inc','tools/check_first_risk_live/main.odin','src/sim/geometry/action_first_risk.odin','src/sim/records/recovery_refresh.odin','src/sim/numeric/action_injury_risk.odin']
 assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=count,mismatches=0,RNG_calls=sum(struct.unpack_from('<I',raw,12+k*size+80)[0]for k in range(count)),cleanup=end,checker_output=output,raw_second_argument_words=sorted({struct.unpack_from('<I',raw,12+k*size+16)[0]for k in range(count)}),first_null_cases=sum(struct.unpack_from('<I',raw,12+k*size+12)[0]==0 for k in range(count)),second_null_cases=sum(struct.unpack_from('<I',raw,12+k*size+20)[0]==0 for k in range(count)),precisions=sorted({struct.unpack_from('<I',raw,12+k*size+4)[0]for k in range(count)}),mutations_detected=len(tests),trace_sha256=digest(trace),corpus_sha256=digest(binary),inputs_sha256=digest(Path(str(trace)+'.inputs.bin')),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Real first-player risk with supported recovery only; no second-player/events or full match equivalence.','No additional rare branch coverage beyond the listed observed commands/precision.'])
 (ROOT/'research/experiments/first-risk-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
