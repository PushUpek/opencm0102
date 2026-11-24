#!/usr/bin/env python3
"""Compare actual0084B8B0/0053DBA0 with raw mode1 staff names."""
import json,subprocess
from pathlib import Path
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest
from prepare_staff_name_equal import prepare

def main():
 prepare();assert digest(ROOT/'game/cm0102.exe')==TARGET
 native=ROOT/'build/staff-name-equal-original.exe';checker=ROOT/'build/check-staff-name-equal'
 run([CC,'-O0','-Ibuild','-Wl,--image-base,0x10000000','tools/penalty_oracle/staff_name_equal.c','-o',str(native)])
 run(['/opt/homebrew/bin/odin','build','tools/check_staff_name_equal','-o:speed','-out:'+str(checker)])
 files=[ROOT/('build/staff-name-equal-'+s+'.bin')for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(p)])
 assert files[0].read_bytes()==files[1].read_bytes()
 stdout,_=run([str(checker),str(files[0])]);assert stdout=='cases=8192 staff_full_name_equal=true mismatches=0 positives=727 alias_guard=true'
 mutations=[]
 for name,offset in [('compare',20),('length',24),('text',288)]:
  b=bytearray(files[0].read_bytes());b[12+offset]^=1;p=ROOT/'build/staff-name-equal-mutated.bin';p.write_bytes(b);r=subprocess.run([str(checker),str(p)],cwd=ROOT,capture_output=True,text=True);assert r.returncode==3;mutations.append(name)
 paths=['src/sim/records/staff_full_name_equal.odin','tools/check_staff_name_equal/main.odin','tools/penalty_oracle/staff_name_equal.c','tools/penalty_oracle/late_player_publication.c','tools/penalty_oracle/prepare_staff_name_equal.py','tools/penalty_oracle/run_staff_name_equal.py','build/staff-name-equal-relocations.inc','build/staff-name-equal-hooks.inc']
 r=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=8192,mismatches=0,positive_results=727,repeat_identical=True,precisions=[24,53,64],control_word_and_top_preserved=True,mutation_controls=mutations,populated_alias_table_unknown=True,checker_stdout=stdout,corpus_sha256=digest(files[0]),oracle_sha256=digest(native),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},scope='Actual0084B8B0 calling actual0053DBA0 mode1 and00600740 with raw NULL/empty names,first/last/common override,case-sensitive bytes,initialized session/current-human roots and empty alias table. Only sprintf CRT primitive supplied by harness; no name helper answer substituted.500-byte output/length/equality,repeat,CW/TOP,three mutations; populated aliases remain unknown. No full-match acceptance.')
 (ROOT/'research/experiments/staff-full-name-equal-2026-11-19.json').write_text(json.dumps(r,indent=2)+'\n');print(stdout+'; repeat/CW/TOP/three mutations PASS')
if __name__=='__main__':main()
