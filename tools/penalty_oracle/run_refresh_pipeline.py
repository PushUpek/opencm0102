#!/usr/bin/env python3
"""Compare original refresh pipeline fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-pipeline.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_pipeline.c','-o','build/refresh_pipeline_oracle.exe'])
run([ODIN,'build','tools/check_refresh_pipeline','-o:speed','-out:build/check_refresh_pipeline'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_pipeline_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh pipeline' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_pipeline'),str(output)])
count=int(text);assert count==3*32*4*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/refresh_pipeline.odin','src/sim/penalty/refresh_section.odin','src/sim/penalty/refresh_locals.odin','src/sim/penalty/refresh_adjustment.odin','src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_earlier.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/penalty.odin','src/legacy/date/difference.odin','src/legacy/match/source_selection.odin','research/experiments/source-selector-static.json','tools/check_refresh_pipeline/main.odin','tools/penalty_oracle/refresh_pipeline.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_pipeline.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EC010..0x006ECA83','cases':count,'comparisons':count*8,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null source records; club parent traversal and general aliases excluded','Both original source selections execute inside original prefix; additional selector call only captures expected slot','Finite profiles; only prefix of full 0x006EC010, no later attribute writes or live match','Source slots 11..19 produce zero mask through original reader']}
(ROOT/'research/experiments/refresh-pipeline-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*8,'mismatches':0}))
