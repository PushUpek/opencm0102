#!/usr/bin/env python3
"""Check the whole bounded006E2F20 path, not separately supplied block answers."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','-B','tools/penalty_oracle/build_coach_domestic_relocations.py'])
 exe=ROOT/'build/coach_domestic_score_original.exe';checker=ROOT/'build/g2-check-coach-domestic-score'
 run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_domestic_score.c','-o',str(exe)])
 run(['/opt/homebrew/bin/odin','build','tools/check_coach_domestic_score','-o:speed','-out:'+str(checker)])
 win=lambda p:'Z:'+str(p).replace('/','\\')
 files=[ROOT/('build/g2-coach-domestic-'+s+'.bin')for s in ['original','repeat']]
 for p in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 assert files[0].read_bytes()==files[1].read_bytes()
 output,_=run([str(checker),str(files[0])]);assert output=='cases=49152 coach_domestic_score=true mismatches=0'
 mutations=[]
 for offset in [341,345,376]:
  raw=bytearray(files[0].read_bytes());raw[12+offset]^=1;p=ROOT/'build/g2-coach-domestic-mutated.bin';p.write_bytes(raw)
  r=subprocess.run([str(checker),str(p)],cwd=ROOT,capture_output=True,text=True);assert r.returncode==3 and 'mismatch' in r.stderr;mutations.append(offset)
 paths=['tools/penalty_oracle/coach_domestic_score.c','tools/penalty_oracle/coach_domestic_relocations.inc','tools/penalty_oracle/build_coach_domestic_relocations.py','tools/penalty_oracle/recovery_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_domestic_score.py','tools/check_coach_domestic_score/main.odin']
 paths += [str(p.relative_to(ROOT))for folder in ['geometry','records','numeric','random','penalty']for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=49152,precisions=[24,53,64],mismatches=0,repeat_identical=True,mutated_result_offsets_detected=mutations,control_word_and_top_preserved=True,checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(exe),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},scope='Whole original006E2F20 and actual callees. Domestic policy8A0CB/8A1CB, no explicit coach/minimum/human list/club owner, direct or absent first DB link. Raw history/recovery/injury rows, live or missing player, role/options/preferences and same-club final score composed by the port. Checks return and full31-byte recovery/8-byte date scratch; not all EXE scratch globals. Warm club/injury rows; other cold paths unsupported. No original helper answer or rating matrix supplied to production, and no extra complete G2 root.')
 (ROOT/'research/experiments/coach-domestic-score-2026-11-10.json').write_text(json.dumps(report,indent=2)+'\n');print(output+'; repeat/CW/TOP/3 mutations PASS')
if __name__=='__main__':main()
