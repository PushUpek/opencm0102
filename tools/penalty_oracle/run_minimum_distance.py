#!/usr/bin/env python3
"""Prepare bit-exact original cases for 006C3950 before porting it."""
import json
import struct
from collections import Counter
from datetime import datetime, timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/minimum_distance.c','-o','build/minimum_distance_oracle.exe'])
    output=ROOT/'build/minimum-distance-original.bin';repeat=ROOT/'build/minimum-distance-repeat.bin'
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(ROOT/'build/minimum_distance_oracle.exe'),str(original)]
    for path in (output,repeat):run(command+['Z:'+str(path).replace('/','\\')])
    assert output.read_bytes()==repeat.read_bytes()
    bits=[int(x,16) for x in json.loads((ROOT/'research/structures/pitch-distance-table.json').read_text())['float32_bits']]
    raw=output.read_bytes();count=3*2*12*3*108*108;assert len(raw)==4*count
    values=struct.unpack('<'+str(count)+'I',raw);index=0;errors=[];histogram=Counter()
    for mode in (24,53,64):
        for side in (0,1):
            for scenario in range(12):
                for flag in (0,1,255):
                    for sy in range(12):
                        for sx in range(9):
                            for ty in range(12):
                                for tx in range(9):
                                    expected=bits[abs(sy-ty)*9+abs(sx-tx)]
                                    if scenario in (0,2,4,7) or (scenario==5 and flag==0):expected=0x459c4000
                                    if scenario==8:expected=0
                                    if values[index]!=expected:errors.append(dict(index=index,mode=mode,side=side,scenario=scenario,flag=flag,original=values[index],expected=expected))
                                    if expected in (0,0x459c4000):histogram[hex(expected)]+=1
                                    index+=1
    paths=['tools/penalty_oracle/minimum_distance.c','tools/penalty_oracle/run_minimum_distance.py',
           'tools/penalty_oracle/main.c','research/functions/minimum-distance-static.json']
    result=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='0x006C3950',
        cases=count,contract_mismatches=len(errors),first_mismatches=errors[:10],repeat_identical=True,
        x87_precision=[24,53,64],sides=[0,1],include_busy_bytes=[0,1,255],
        scenarios=['no eligible entry','ordinary distance','word 1','word 2','word 3','busy entry','word 256','word 257','zero second entry','last entry','slot 11','null player match'],
        special_value_counts=dict(histogram),output_sha256=digest(output),
        order=['precision','side','scenario','include_busy','source y/x','target y/x'],
        sources_sha256={p:digest(ROOT/p) for p in paths},
        limitations=['Original private PE only; no production Odin port or live invocation claim',
          'Returns original float32 promoted through ST0; preserved float32 bits compared',
          'Three absolute operands relocated; original relative calls and filtering execute unchanged',
          'Shared loader patches an unused penalty fragment in private memory',
          'No match-buffer writes and unchanged x87 control word checked by native harness'])
    (ROOT/'research/experiments/minimum-distance-original-result.json').write_text(json.dumps(result,indent=2)+'\n')
    print(f'original minimum cases={count} contract_mismatches={len(errors)} repeat_identical=true')
    assert not errors,errors[:3]
    assert digest(original)==TARGET

if __name__=='__main__':main()
