#!/usr/bin/env python3
"""Original league FT helper chain against a bounded first-round proof."""
import json,subprocess
from pathlib import Path
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest
from prepare_league_first_round import prepare

def main():
 prepare();assert digest(ROOT/'game/cm0102.exe')==TARGET
 native=ROOT/'build/league-first-round-original.exe';checker=ROOT/'build/check-league-first-round'
 run([CC,'-O0','-Ibuild','-Wl,--image-base,0x10000000','tools/penalty_oracle/league_first_round.c','-o',str(native)])
 run(['/opt/homebrew/bin/odin','build','tools/check_league_first_round','-o:speed','-out:'+str(checker)])
 files=[ROOT/('build/league-first-round-'+s+'.bin') for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
 assert files[0].read_bytes()==files[1].read_bytes()
 stdout,_=run([str(checker),str(files[0])]);assert stdout=='cases=8192 league_first_round=true mismatches=0 guards=7'
 raw=bytearray(files[0].read_bytes());raw[12+24]^=1;bad=ROOT/'build/league-first-round-mutated.bin';bad.write_bytes(raw)
 result=subprocess.run([str(checker),str(bad)],text=True,capture_output=True,cwd=ROOT);assert result.returncode==3 and 'mismatch' in result.stderr
 sources=['tools/penalty_oracle/league_first_round.c','tools/penalty_oracle/late_player_publication.c','tools/penalty_oracle/prepare_league_first_round.py','tools/penalty_oracle/run_league_first_round.py','tools/check_league_first_round/main.odin','src/sim/records/league_first_round.odin','src/sim/records/full_time_league_gate.odin','build/league-first-round-relocations.inc','build/league-first-round-hooks.inc']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=8192,mismatches=0,repeat_identical=True,mutation_detected=True,unknown_guards=7,precisions=[24,53,64],control_word_and_top_preserved=True,members_unmodified=True,checker_stdout=stdout,corpus_sha256=digest(files[0]),oracle_sha256=digest(native),checker_sha256=digest(checker),sources_sha256={s:digest(ROOT/s) for s in sources},scope='Actual004B0700/006854A0 with actual00687710 clone,00685F60 fixture update,006827D0 table ordering,00683210 comparator,0068AAD0 points rule and00687970 release. Only allocation/free/qsort CRT primitives supplied by harness; comparator and all football helpers original.3..20 clubs,2..61 rounds,raw zero season stats,non-NULL/NULL independent rank-history buffers,home/away/third club. Own port proves non-qualification without reproducing unused scratch allocations or sort tie order. Populated season,head-to-head,unknown virtual rule,point scheme,insufficient rounds,duplicate clubs/missing participant remain unknown. No native helper answer fed to port; no full-match acceptance.')
 (ROOT/'research/experiments/league-first-round-2026-11-19.json').write_text(json.dumps(report,indent=2)+'\n');print(stdout+'; repeat/CW/TOP/mutation PASS')
if __name__=='__main__':main()
