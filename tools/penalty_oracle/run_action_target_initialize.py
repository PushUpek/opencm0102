#!/usr/bin/env python3
"""Actual selector initialization with raw sides, pitch bytes and cached exits."""
import json,subprocess,struct
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_initialize.c','-o','build/action_target_initialize_oracle.exe'])
 paths=[ROOT/f'build/action-target-initialize-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_initialize_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+24576*48
 run([ODIN,'build','tools/check_action_target_initialize','-out:build/check_action_target_initialize'])
 checker=ROOT/'build/check_action_target_initialize';output,_=run([str(checker),str(paths[0])]);bad=ROOT/'build/action-target-initialize-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*48+off for k in [0,3,7,15,127,1023,4095,24575]for off in ([28,32,36,40,44] if struct.unpack_from('<I',raw,12+k*48+28)[0] else [28,44])]
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_target_initialize.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_initialize.py','tools/check_action_target_initialize/main.odin','src/sim/geometry/action_target_initialize.odin','src/sim/geometry/distance.odin','src/sim/numeric/action_target_factor.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=24576,mismatches=0,repeat_identical=True,CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,entry='006C87E0',exits=['006C8924','006C98AB'],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Actual initialization with source-present/null fallback side, raw signed pitch bytes, cached-source early return and x87 PC24/53/64.','Stops before reading the cell count at006C8924 and unwinds via original epilogue. No candidate body or full selector.'])
 (ROOT/'research/experiments/action-target-initialize-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
