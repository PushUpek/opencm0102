#!/usr/bin/env python3
"""Validate bounded actual0048F150; no game process or helper-result adapters."""
import json,subprocess
from pathlib import Path
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 exe=ROOT/'build/coach_league_standings_original.exe';checker=ROOT/'build/g4-check-coach-league-standings'
 run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_league_standings.c','-o',str(exe)])
 run(['/opt/homebrew/bin/odin','build','tools/check_coach_league_standings','-o:speed','-out:'+str(checker)])
 win=lambda p:'Z:'+str(p).replace('/','\\')
 files=[ROOT/('build/g4-coach-league-standings-'+s+'.bin')for s in ['original','repeat']]
 for p in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 assert files[0].read_bytes()==files[1].read_bytes()
 output,_=run([str(checker),str(files[0])]);assert output=='cases=32768 coach_league_standings=true mismatches=0'
 raw=bytearray(files[0].read_bytes());raw[12+811]^=1;bad=ROOT/'build/g4-coach-league-standings-mutated.bin';bad.write_bytes(raw)
 rejected=subprocess.run([str(checker),str(bad)],capture_output=True,text=True,cwd=ROOT);assert rejected.returncode==3 and 'mismatch' in rejected.stderr
 paths=['tools/penalty_oracle/coach_league_standings.c','tools/penalty_oracle/coach_league_relocations.inc','tools/penalty_oracle/run_coach_league_standings.py','tools/penalty_oracle/main.c','tools/check_coach_league_standings/main.odin','src/sim/records/coach_league_eligibility.odin','src/sim/records/domestic_standings_lookup.odin','tools/penalty_oracle/coach_league_eligibility.c','tools/penalty_oracle/domestic_lookup_relocations.inc']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=32768,mismatches=0,repeat_identical=True,mutation_detected=True,checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(exe),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},scope='Actual0048F150 invoking actual007E6F20/005C6710; exact absolute operand relocations, no substituted helper return. Raw null/non-null roots, six special IDs, secondary competition pointer/count, signed child slots, member types1/2, flags and draws. Reached statistics object uses signed-ID sorted rows and NULL cache; sorting/cache paths unsupported. Component validation only, not live integration or G2 closure.')
 (ROOT/'research/experiments/coach-league-standings-2026-11-19.json').write_text(json.dumps(report,indent=2)+'\n');print(output+'; repeat/mutation PASS')
if __name__=='__main__':main()
