#!/usr/bin/env python3
"""Compare original overlap/visibility rules, including signed marker bytes."""
import json,random,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE hash')
files=sorted((ROOT/'game/Data').glob('*.pct'));snapshots={p:digest(p) for p in files}
inputs=[p.read_bytes() for p in files];rng=random.Random(0x5b3460)
# Every byte value as the selected marker against five comparison values.
for value in range(256):
    for other in [0,1,127,128,255]:
        data=bytearray(inputs[0]);struct.pack_into('<3H',data,258,0x204,0x204,0x204);data[280:283]=bytes([other,value,other])
        inputs.append(data)
# Duplicate-point classes and random multi-way overlap patterns across the grid.
for i in range(1000):
    data=bytearray(inputs[i%len(files)]);pool=[(0,0),(13,17),(26,35),(rng.randrange(27),rng.randrange(36))]
    for slot in range(11):
        struct.pack_into('<H',data,258+slot*2,rng.choice([1,0x204,0x410]));data[280+slot]=rng.randrange(256)
        for state in range(2):
            for cell in range(12):struct.pack_into('<hh',data,313+slot*96+state*48+cell*4,*rng.choice(pool))
    inputs.append(data)
(ROOT/'build').mkdir(exist_ok=True)
bundle=ROOT/'build/tactic-visibility.bundle';output=ROOT/'build/tactic-visibility.bin'
bundle.write_bytes(struct.pack('<I',len(inputs))+b''.join(struct.pack('<I',len(data))+data for data in inputs))
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_visibility.c','-o',str(ROOT/'build/tactic_visibility_oracle.exe')])
run([ODIN,'build','tools/check_tactic_visibility','-o:speed','-out:build/check_tactic_visibility'])
_,log=run([WINE,'--bottle','cm01-02','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_visibility_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if 'exception' in log.lower() or 'page fault' in log.lower() or f'completed {len(inputs)} original visibility tactics' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_tactic_visibility'),str(bundle),str(output)])
counts=list(map(int,text.split()))
if counts!=[len(inputs),len(inputs)*11*25]:raise RuntimeError(text)
if digest(original)!=TARGET or any(digest(p)!=s for p,s in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/tactics/visibility.odin','src/legacy/tactics/pct.odin','tools/check_tactic_visibility/main.odin','tools/penalty_oracle/tactic_visibility.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_visibility.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'tactics':counts[0],'function_comparisons':counts[1],'mismatches':0,'overview_function':'0x005B3460','grid_function':'0x005B4EE0','marker_values':'all 256 byte values, interpreted as signed char by original','grid_domain':'both states and actual 3x4 cells only','sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'limitations':['Isolated original helpers; no live rendering verification','Original 0x005B4EE0 accepts wider bounds than actual 3x4 layout; wider inputs deliberately excluded','Finite overlap corpus, not every arrangement of eleven points/markers']}
(ROOT/'research/experiments/tactic-visibility-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'tactics':counts[0],'comparisons':counts[1]}))
