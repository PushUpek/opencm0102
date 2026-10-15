#!/usr/bin/env python3
"""Compare original refresh pipeline fragment with Odin."""
import json
import struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-through-longshots.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_through_longshots.c','-o','build/refresh_through_longshots_oracle.exe'])
run([ODIN,'build','tools/check_refresh_through_longshots','-o:speed','-out:build/check_refresh_through_longshots'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_through_longshots_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh through longshots' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_through_longshots'),str(output)])
count=int(text);assert count==3*32*4*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/refresh_through_heading.odin','src/legacy/match/refresh_through_handling.odin','src/sim/penalty/working_heading.odin','src/legacy/match/refresh_through_99.odin','tools/penalty_oracle/saved_context_fixture.h','src/legacy/match/refresh_through_95.odin','src/sim/penalty/working_99.odin','src/legacy/match/refresh_through_8d.odin','src/sim/penalty/working_float.odin','src/legacy/match/refresh_through_8d_masks.odin','src/sim/penalty/working_power.odin','src/legacy/match/refresh_through_7d.odin','src/legacy/match/opponent_predicate.odin','src/legacy/tactics/predicate.odin','src/sim/penalty/working_8d.odin','src/sim/penalty/refresh_earlier.odin','src/legacy/match/refresh_pipeline.odin','src/legacy/match/refresh_through_longshots.odin','src/legacy/match/working_attribute.odin','src/legacy/match/human_control.odin','src/legacy/match/positions.odin','src/legacy/tactics/pct.odin','src/sim/penalty/working_base.odin','src/sim/penalty/working_finish.odin','tools/penalty_oracle/human_control_fixture.h','src/sim/penalty/refresh_section.odin','src/sim/penalty/refresh_locals.odin','src/sim/penalty/refresh_adjustment.odin','src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_earlier.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/penalty.odin','src/legacy/date/difference.odin','src/legacy/match/source_selection.odin','research/experiments/source-selector-static.json','tools/check_refresh_through_longshots/main.odin','tools/penalty_oracle/refresh_through_longshots.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_through_longshots.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EC010..0x006ECFE2','cases':count,'comparisons':count*17,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null source records; club parent traversal and general aliases excluded','Both original source selections execute inside original prefix; additional selector call only captures expected slot','Includes full +0x99 with actual related-record classifier and CRT power; Handling, Heading and LongShots included; fields from 0x006ECFE3 excluded; no live match','Source slots 11..19 produce zero mask through original reader','Diagnostic trampoline saves old local1C before original FSTP reuses it; replaced original instructions still execute']}
captured=output.read_bytes()
report['final_values_above_16_with_high']=sum(struct.unpack_from('<f',captured,i+32)[0]>16 and struct.unpack_from('<I',captured,i+28)[0]!=0 for i in range(0,len(captured),60))
(ROOT/'research/experiments/refresh-through-longshots-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*17,'mismatches':0}))
