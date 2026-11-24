#!/usr/bin/env python3
"""Check the whole bounded006E2F20 path, not separately supplied block answers."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','-B','tools/penalty_oracle/build_coach_domestic_relocations.py'])
 exe=ROOT/'build/coach_season_positive_score_original.exe';checker=ROOT/'build/g4-check-coach-season-positive-score'
 run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_season_positive_score.c','-o',str(exe)])
 run(['/opt/homebrew/bin/odin','build','tools/check_coach_season_positive_score','-o:speed','-out:'+str(checker)])
 win=lambda p:'Z:'+str(p).replace('/','\\')
 files=[ROOT/('build/g4-coach-season-positive-score-'+s+'.bin')for s in ['original','repeat']]
 for p in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 assert files[0].read_bytes()==files[1].read_bytes()
 output,_=run([str(checker),str(files[0])]);assert output=='cases=49152 coach_season_positive_score=true mismatches=0'
 mutations=[]
 for offset in [341,345,376]:
  raw=bytearray(files[0].read_bytes());raw[12+offset]^=1;p=ROOT/'build/g4-coach-season-positive-score-mutated.bin';p.write_bytes(raw)
  r=subprocess.run([str(checker),str(p)],cwd=ROOT,capture_output=True,text=True);assert r.returncode==3 and 'mismatch' in r.stderr;mutations.append(offset)
 paths=['tools/penalty_oracle/coach_season_positive_score.c','tools/penalty_oracle/coach_domestic_relocations.inc','tools/penalty_oracle/build_coach_domestic_relocations.py','tools/penalty_oracle/recovery_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_season_positive_score.py','tools/check_coach_season_positive_score/main.odin']
 paths += [str(p.relative_to(ROOT))for folder in ['geometry','records','numeric','random','penalty']for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=49152,precisions=[24,53,64],mismatches=0,repeat_identical=True,mutated_result_offsets_detected=mutations,control_word_and_top_preserved=True,checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(exe),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},scope='Whole original006E2F20 and real005407E0/006E86D0/00544410 with an explicit AI coach and raw manager attributes.49152 controlled same-club inputs, policies9A0CB/9A1CB,PC24/53/64. No replaced football helper or native rating matrix. Compare return,recovery31B,date scratch8B; identical repeat and3 mutations,CW/TOP. Raw80B links vary across all16 state nibbles and wage flags; real008C7260 executes with positive raw season flags/table and real008C7560/0053D740 primary nationality class2. Other nationality qualifications, human coaches and other-policy branches remain unsupported')
 (ROOT/'research/experiments/coach-season-positive-score-2026-11-19.json').write_text(json.dumps(report,indent=2)+'\n');print(output+'; repeat/CW/TOP/3 mutations PASS')
if __name__=='__main__':main()
