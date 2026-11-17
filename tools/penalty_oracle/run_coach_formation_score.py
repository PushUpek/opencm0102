#!/usr/bin/env python3
"""Exercise whole original006E2F20 with the actual 8C1/8800 policies."""
import json,subprocess
from pathlib import Path
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 source=ROOT/'tools/penalty_oracle/coach_domestic_score.c';text=source.read_text();old='j&1?0x8a1cb:0x8a0cb';assert text.count(old)==1
 # Change controlled raw input policies only. The mapped original code,
 # real callee closure and CW/TOP checks are the existing oracle.
 generated=ROOT/'build/coach-domestic-formation.c';generated.write_text(text.replace(old,'j&1?0x8c1:0x8800'))
 exe=ROOT/'build/coach-domestic-formation.exe';checker=ROOT/'build/check-coach-formation'
 run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Itools/penalty_oracle','-Wl,--image-base,0x10000000',str(generated),'-o',str(exe)])
 run(['/opt/homebrew/bin/odin','build','tools/check_coach_domestic_score','-o:speed','-out:'+str(checker)])
 win=lambda p:'Z:'+str(p).replace('/','\\')
 files=[ROOT/('build/coach-formation-'+s+'.bin')for s in ['original','repeat']]
 for p in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 assert files[0].read_bytes()==files[1].read_bytes()
 stdout,_=run([str(checker),str(files[0])]);assert stdout=='cases=49152 coach_domestic_score=true mismatches=0'
 mutations=[]
 for offset in [341,345,376]:
  raw=bytearray(files[0].read_bytes());raw[12+offset]^=1;p=ROOT/('build/coach-formation-mutated-'+str(offset)+'.bin');p.write_bytes(raw)
  result=subprocess.run([str(checker),str(p)],cwd=ROOT,capture_output=True,text=True);assert result.returncode==3;mutations.append(offset)
 paths=[source,generated,ROOT/'tools/penalty_oracle/coach_domestic_relocations.inc',ROOT/'tools/penalty_oracle/recovery_relocations.inc',ROOT/'tools/penalty_oracle/main.c',Path(__file__),ROOT/'tools/check_coach_domestic_score/main.odin']
 paths += [p for folder in ['geometry','records','numeric','random','penalty']for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
 report=dict(date='2026-11-17',target_sha256=TARGET,cases=49152,precisions=[24,53,64],policies=['8C1','8800'],mismatches=0,repeat_identical=True,mutations=mutations,checker_stdout=stdout,corpus_sha256=digest(files[0]),oracle_sha256=digest(exe),checker_sha256=digest(checker),sources_sha256={str(p.resolve().relative_to(ROOT)):digest(p)for p in paths},scope='Controlled raw input variant of whole original006E2F20 and actual callees. No explicit coach, owner, minimum or human list. 8C1/8800 skip initial recovery and injury lookup and do not enable the2000 captain or80000 team-preference bonuses. Actual formation selection is not integrated by this score test. Compare return,31-byte recovery row and8-byte date scratch; repeat/CW/TOP and three mutations. No native rating matrix or helper answer supplied to the port.')
 (ROOT/'research/experiments/coach-formation-score-2026-11-17.json').write_text(json.dumps(report,indent=2)+'\n');print(stdout+'; repeat/CW/TOP/3 mutations PASS')

if __name__=='__main__':main()
