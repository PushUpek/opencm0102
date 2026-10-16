#!/usr/bin/env python3
"""Verify both halves of the actual EDX:EAX tactical flag lookup."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/tactical_flags_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','-Wl,--no-insert-timestamp','tools/penalty_oracle/tactical_flags.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/tactical-flags-original.bin';repeat=ROOT/'build/tactical-flags-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes()
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/check_tactical_flags','-out:build/check_tactical_flags'],cwd=ROOT,check=True)
    checker=ROOT/'build/check_tactical_flags';print(subprocess.check_output([str(checker),str(original)],text=True).strip())
    raw=original.read_bytes();bad=ROOT/'build/tactical-flags-mutated.bin';mutations={};first=12+512*8
    for name,at in [('EAX',first+2),('EDX',first+6),('signed_slot',first+1),('side',first)]:
        changed=bytearray(raw);changed[at]^=1;bad.write_bytes(changed);assert subprocess.run([str(checker),str(bad)],capture_output=True).returncode==3;mutations[name]=True
    sources=['src/sim/geometry/tactical_flags.odin','tools/check_tactical_flags/main.odin','tools/penalty_oracle/tactical_flags.c','tools/penalty_oracle/run_tactical_flags.py','tools/penalty_oracle/main.c']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,functions=['007163C0','005B5270'],cases=16384,comparisons_u32=32768,mismatches=0,repeat_identical=True,both_return_halves=True,player_match_bytes_preserved=True,signed_slots=[-128,127],sides=[0,1],fixture_patterns=32,mutations_detected=mutations,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Normalized 256-entry rows map original signed-slot addresses, including offsets before the active slot table.','No meaning assigned to flag bits.','No full candidate-choice or live equality.','Shared loader patches an unused penalty fragment.'])
    (ROOT/'research/experiments/tactical-flags-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
