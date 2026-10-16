#!/usr/bin/env python3
"""Preserve repeatable outputs of the original bounded dispatcher preparation step."""
import json,re,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/spatial_preparation.c','-o','build/spatial_preparation_oracle.exe'])
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(ROOT/'build/spatial_preparation_oracle.exe'),str(original)]
    output=ROOT/'build/spatial-preparation-original.bin';repeat=ROOT/'build/spatial-preparation-repeat.bin';logs=[]
    for p in (output,repeat):
        _,log=run(command+['Z:'+str(p).replace('/','\\')]);logs.append(log.strip())
    assert logs[0]==logs[1] and output.read_bytes()==repeat.read_bytes()
    found=re.search(r'cases=(\d+) private_rng=(\[.*\])',logs[0]);assert found
    assert int(found[1])==909792 and output.stat().st_size==909792*5
    data=output.read_bytes();assert struct.unpack_from('<IB',data)==(0x459c4000,0)
    assert struct.unpack_from('<IB',data,len(data)-5)==(0,60)
    sources=['tools/penalty_oracle/spatial_preparation.c','tools/penalty_oracle/run_spatial_preparation.py',
             'tools/penalty_oracle/main.c','research/functions/spatial-preparation-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
        step_entry='0x00711046',step_exit_before='0x00711096',original_cases=909792,
        output_sha256=digest(output),repeat_identical=True,record_bytes=5,
        record_format='little-endian u32 local_60_bits, u8 AL',
        order=['precision PC24/53/64','subject side 0/1','scenario 0..12','candidate y/x','subject y/x'],
        private_pe_rng_raw=json.loads(found[2]),rng_calls_in_complete_static_graph=0,
        no_match_or_tactic_or_rng_global_changes=True,x87_top_and_control_preserved=True,
        sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Executes original 80-byte preparation span and complete relative-call dependencies in private PE',
            'Not a full dispatcher/action and not a live step trace',
            'Five dependency absolute operands relocated; jump inserted only at exclusive exit to capture local and AL',
            'Shared PE loader also patches an unused penalty fragment',
            'Private PE RNG globals are raw initial values, not an initialized live-game stream',
            'Parent guards and later decision/event processing are outside boundary'])
    (ROOT/'research/experiments/spatial-preparation-original-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(logs[0]+' repeat_identical=true')
    assert digest(original)==TARGET

if __name__=='__main__':main()
