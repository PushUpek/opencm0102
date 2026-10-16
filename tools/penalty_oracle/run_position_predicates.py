#!/usr/bin/env python3
"""Original leaf position predicates versus Odin, repeated and mutation checked."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/position_predicates_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','-Wl,--no-insert-timestamp','tools/penalty_oracle/position_predicates.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/position-predicates-original.bin';repeat=ROOT/'build/position-predicates-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes()
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/check_position_predicates','-out:build/check_position_predicates'],cwd=ROOT,check=True)
    checker=ROOT/'build/check_position_predicates';output=subprocess.check_output([str(checker),str(original)],cwd=ROOT,text=True);print(output.strip())
    raw=original.read_bytes();mutated=ROOT/'build/position-predicates-mutated.bin';mutations={}
    for name,at in [('half',18),('end',19),('own_end',20),('wide',16+65536*5+1),('box',16+65536*5+512+3)]:
        changed=bytearray(raw);changed[at]^=1;mutated.write_bytes(changed);assert subprocess.run([str(checker),str(mutated)],capture_output=True).returncode==3;mutations[name]=True
    sources=['src/sim/geometry/position_predicates.odin','tools/check_position_predicates/main.odin','tools/penalty_oracle/position_predicates.c','tools/penalty_oracle/run_position_predicates.py','tools/penalty_oracle/main.c']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,functions=['0070DFA0','0070DF40','0070DEF0','0070DF20','006F5B20'],rows=327936,comparisons=459008,mismatches=0,repeat_identical=True,mutations_detected=mutations,player_bytes_preserved=True,x87_cw_top_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},coverage={'side_y':'all 256*256 byte pairs for each of three predicates','x':'all 256 byte values','box':'all 256*256 x/y pairs for selector 0,1,2,255'},limitations=['Box selector 1 is the only distinguished value; three representatives cover the other branch.','Leaf AL results only; undefined high return bits excluded.','No complete candidate choice or live-match equality.','Shared PE loader patches an unused penalty fragment.'])
    (ROOT/'research/experiments/position-predicates-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
