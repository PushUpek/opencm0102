#!/usr/bin/env python3
"""Compare complete0062C590 on the bounded recovery refresh domain."""
import json
import subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 native=ROOT/'build/recovery_condition_original.exe';checker=ROOT/'build/g2-check-recovery-condition'
 run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/recovery_condition.c','-o',str(native)])
 run(['/opt/homebrew/bin/odin','build','tools/check_recovery_condition','-o:speed','-out:'+str(checker)])
 files=[ROOT/('build/g2-recovery-condition-'+s+'.bin')for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
 assert files[0].read_bytes()==files[1].read_bytes()
 output,_=run([str(checker),str(files[0])]);assert output=='cases=196608 recovery_condition=true mismatches=0'
 detected=[]
 for at in [135,166,174]:
  raw=bytearray(files[0].read_bytes());raw[12+at]^=1
  bad=ROOT/'build/g2-recovery-condition-mutated.bin';bad.write_bytes(raw)
  result=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True)
  assert result.returncode==3 and 'mismatch' in result.stderr;detected.append(at)
 paths=['tools/penalty_oracle/recovery_condition.c','tools/penalty_oracle/recovery_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_recovery_condition.py','tools/check_recovery_condition/main.odin']
 paths += [str(p.relative_to(ROOT))for folder in ['records','numeric']for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=196608,precisions=[24,53,64],mismatches=0,repeat_identical=True,control_word_and_top_preserved=True,mutated_result_offsets_detected=detected,checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(native),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},scope='Actual0062C590 with real0062C400/0062C680/0054CC30/CRT. Full return,31-byte recovery row and8-byte date scratch compared. Null/out-of-range, warm club/injury rows, missing info, cold clubless/no-injury refresh, signed16 quality, injury date classification and percentage. Cold club/injury paths explicitly unsupported; no supplied helper outputs and no extra completed G2 roots.')
 (ROOT/'research/experiments/recovery-condition-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n')
 print(output+'; repeat and 3 output mutations PASS')
if __name__=='__main__':main()
