#!/usr/bin/env python3
"""Compare original source selector fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/source-selector.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/source_selector.c','-o','build/source_selector_oracle.exe'])
run([ODIN,'build','tools/check_source_selector','-o:speed','-out:build/check_source_selector'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/source_selector_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed source selector' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_source_selector'),str(output)])
count=int(text);assert count==32*7*3*4*25
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/source_selection.odin','research/experiments/source-selector-static.json','tools/check_source_selector/main.odin','tools/penalty_oracle/source_selector.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_source_selector.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_functions':['0x00897590','0x008982B0','0x00600A50 (managed/no-parent paths)','0x005409B0','0x0053B900'],'cases':count,'comparisons':count*2,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null club and in-range staff records','Parent-club chain traversal remains unsupported','Invalid mapped rows triggering original diagnostic UI not tested','Finite profiles; no live game state']}
(ROOT/'research/experiments/source-selector-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*2,'mismatches':0}))
