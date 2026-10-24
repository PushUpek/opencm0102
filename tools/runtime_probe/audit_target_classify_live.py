#!/usr/bin/env python3
"""Accept only cleanly detached score observations; abnormal traces are diagnostic."""
import argparse,json,struct,subprocess
from pathlib import Path
from collections import Counter
from run import ROOT,TARGET,digest,run

def main():
 p=argparse.ArgumentParser();p.add_argument('--trace',default='build/trace-target-classify-live.jsonl');p.add_argument('--pid',type=int,required=True);p.add_argument('--tid',type=int,required=True);p.add_argument('--diagnostic',action='store_true');a=p.parse_args()
 trace=ROOT/a.trace;events=[json.loads(s)for s in trace.read_text().splitlines()];end=events[-1]
 clean=end.get('event')=='finished'and end.get('restored')==10 and end.get('detached')and end.get('error')==0
 if not a.diagnostic:assert clean,'abnormal collection cannot be accepted'
 raw_path=Path(str(trace)+'.cases.bin');table=Path(str(trace)+'.table.bin');raw=raw_path.read_bytes();magic,count,size=struct.unpack_from('<3I',raw);assert magic==0x324c4354 and 1<=count<=32 and size==842 and len(raw)==12+count*size
 run(['/opt/homebrew/bin/odin','build','tools/check_target_classify_live','-out:build/check_target_classify_live']);checker=ROOT/'build/check_target_classify_live';cmd=[str(checker),str(raw_path),str(table)];out=run(cmd);assert out==run(cmd)
 counts=Counter();samples={}
 for k in range(count):
  b=raw[12+k*size:];pc=struct.unpack_from('<I',b,4)[0];draws=struct.unpack_from('<I',b,838)[0];skipped=struct.unpack_from('<I',b,506)[0]
  counts[f'PC{pc}']+=1;counts['skipped']+=skipped;counts['RNG']+=draws;counts['role_calls']+=struct.unpack_from('<I',b,514)[0];samples.setdefault((pc,skipped,draws),k)
 tests=[12+k*size+off for k in samples.values()for off in [486,490,494,498,502,506,510,514,838]]
 bad=ROOT/'build/target-classify-live-mutated.bin';bad.write_bytes(raw)
 try:
  for pos in tests:
   with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
   result=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert result.returncode==3,(pos,result.returncode)
   with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 finally:bad.unlink(missing_ok=True)
 assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
 sources=['tools/runtime_probe/audit_target_classify_live.py','tools/runtime_probe/trace_target_classify.c','tools/runtime_probe/target_classify_live_capture.inc','tools/check_target_classify_live/main.odin','src/sim/geometry/action_target_classify.odin']
 report=dict(date='2026-10-24',pid=a.pid,tid=a.tid,target_sha256=TARGET,cases=count,mismatches=0,accepted_live=bool(clean),diagnostic_only=not clean,counts=dict(counts),cleanup=end,mutations_detected=len(tests),checker_output=out,trace_sha256=digest(trace),corpus_sha256=digest(raw_path),table_sha256=digest(table),audit_current_sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Only006C9613..006C978D/006C986B; classification/rejection, not complete selector. Tactical word read from actual role table.']+(['Game process exited before instruction restoration; exit cause is unknown; matching rows do not validate clean collection. Collector exception logging was added after this attempt; listed source hashes describe the current audit environment, not capture provenance.']if not clean else[]))
 destination=ROOT/('research/experiments/target-classify-abnormal-result.json'if not clean else'research/experiments/target-classify-live-result.json');destination.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
