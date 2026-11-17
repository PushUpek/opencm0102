#!/usr/bin/env python3
"""Compare original006CDD00/006CDD50(flagFF), including real marking helpers."""
import json,subprocess
from datetime import datetime,timezone
from pathlib import Path
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run

def main():
 original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
 exe=ROOT/'build/coach_sub_grid_oracle.exe';checker=ROOT/'build/check_coach_sub_grid';output=ROOT/'build/coach-sub-grid.bin';repeat=ROOT/'build/coach-sub-grid-repeat.bin'
 run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_sub_grid.c','-o',str(exe)])
 run([ODIN,'build','tools/check_coach_sub_grid','-o:speed','-out:'+str(checker)])
 for path in [output,repeat]:
  _,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(exe),str(original),'Z:'+str(path).replace('/','\\')]);assert 'completed sub-grid132' in log
 assert output.read_bytes()==repeat.read_bytes()
 result,_=run([str(checker),str(output)]);assert result=='cases=132 full_arena=true mismatches=0'
 mutations=[12+8+65536+0x215e,12+8+65536+0x4796+0x28,12+8+65536+0x4796+23*446+0x101]
 for offset in mutations:
  raw=bytearray(output.read_bytes());raw[offset]^=1;p=ROOT/('build/coach-sub-grid-mutated-'+str(offset)+'.bin');p.write_bytes(raw)
  run_result=subprocess.run([str(checker),str(p)],cwd=ROOT,capture_output=True,text=True);assert run_result.returncode==3
 paths=[Path(__file__),ROOT/'tools/penalty_oracle/coach_sub_grid.c',ROOT/'tools/penalty_oracle/main.c',ROOT/'tools/penalty_oracle/run.py',ROOT/'tools/check_coach_sub_grid/main.odin',ROOT/'src/sim/match/loop_coach_substitute.odin',ROOT/'src/sim/match/grid_move.odin']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=132,full_arena_bytes=65536,mismatches=0,repeat_identical=True,mutations_rejected=mutations,corpus_sha256=digest(output),source_sha256={str(p.resolve().relative_to(ROOT)):digest(p)for p in paths},scope='Whole original006CDD00 and006CDD50 with actual00714C60/00714CA0, no helper substitution or instruction patches. Both sides,1..11 occupants, first/middle/last removal, bench stale coordinates, three marking links and target-list swaps. Add tests keep count below native capacity. All65536 bytes after each operation compared. FlagFF only, no keeper-emergency path and no live match completion.')
 assert digest(original)==TARGET
 (ROOT/'research/experiments/coach-sub-grid-2026-11-17.json').write_text(json.dumps(report,indent=2)+'\n');print(result+'; repeat and3 mutations PASS')

if __name__=='__main__':main()
