#!/usr/bin/env python3
"""Compare the original angle_corridor closure against Odin, with repeat/mutation proof."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/angle_corridor_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','-Wl,--no-insert-timestamp','tools/penalty_oracle/angle_corridor.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/angle-corridor-original.bin';repeat=ROOT/'build/angle-corridor-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes()
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/check_angle_corridor','-out:build/check_angle_corridor'],cwd=ROOT,check=True)
    checker=ROOT/'build/check_angle_corridor';result=subprocess.run([str(checker),str(original)],cwd=ROOT,capture_output=True,text=True,check=True);print(result.stdout.strip())
    raw=original.read_bytes();fixture=12+4;query=fixture+216*23;bad=ROOT/'build/angle-corridor-mutated.bin';mutations={}
    for name,offset,value in [('result',query+5,raw[query+5]^1),('cell_count',fixture+108*23,0),('signed_slot',fixture+108*23+1,255),('busy_filter',fixture+108*23+2,2),('target',query+3,1)]:
        changed=bytearray(raw);changed[offset]=value;bad.write_bytes(changed)
        tested=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert tested.returncode==3,(name,tested.stdout,tested.stderr);mutations[name]=True
    scenarios,queries=struct.unpack_from('<II',raw,4);offset=12;high=0
    for _ in range(scenarios):
        offset+=4+216*23
        high+=sum(raw[offset+i*6+5]>=128 for i in range(queries));offset+=queries*6
    sources=['tools/penalty_oracle/angle_corridor.c','tools/penalty_oracle/run_angle_corridor.py','tools/penalty_oracle/main.c','tools/check_angle_corridor/main.odin','src/sim/geometry/angle_corridor.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='0x006CBC00',applicable_dependency='0x006CD330 mode 2',cases=scenarios*queries,mismatches=0,repeat_identical=True,precisions=[24,53,64],pitch_endpoint_pairs=108*108,match_sides=[0,1],fixture_patterns=12,high_byte_results=high,mutations_detected=mutations,whole_match_unchanged=True,private_rng_globals_unchanged=True,x87_top_and_control_preserved=True,corpus_sha256=digest(original),sources_sha256={s:digest(ROOT/s) for s in sources},limitations=['Pitch endpoints x=0..8,y=0..11; invalid coordinates rejected by port.','006CD330 mode 2 only; other modes mutate fields and call additional helpers.','Normalized cell snapshots preserve order/duplicates and signed counts/slot/busy.','No live capture or complete 006C6A30/dispatcher equality.','Shared map_image patches an unused penalty fragment; this closure executes its original instructions.'])
    (ROOT/'research/experiments/angle-corridor-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
