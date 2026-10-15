#!/usr/bin/env python3
"""Check the three accumulating F5 flag corrections against original instructions."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/link-flags.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/link_flags.c','-o','build/link_flags_oracle.exe'])
run([ODIN,'build','tools/check_link_flags','-o:speed','-out:build/check_link_flags'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/link_flags_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed link flags' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_link_flags'),str(output)]);cases=int(text);assert cases==3*3*40*256*48
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_link_flags.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_earlier.odin','src/sim/penalty/penalty.odin','tools/penalty_oracle/link_flags.c','tools/check_link_flags/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_link_flags.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EE45B..0x006EE502','phases':['0x006EE496','0x006EE4CB','0x006EE502'],'cases':cases,'comparisons':cases,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Isolated fragment; non-null staff/link; other record required whenever flags2088 is nonzero, as original dereferences it unconditionally','Scalar API accepts zero or finite values with 2^-120<=abs(value)<=2^120; signs of zero preserved','All32 individual flag bits, eight combined/empty cases, all256 signed staff5B bytes; staff57 and other0B boundary fixtures','Three phases restart from the same input; no live match claim','Original instructions execute in a privately mapped image; synthetic frame and endpoint only']}
(ROOT/'research/experiments/link-flags-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':cases,'mismatches':0}))
