#!/usr/bin/env python3
"""Compare ordered trait corrections with bounded20 and25 draws."""
import json,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
raw=original.read_bytes();pe=struct.unpack_from('<I',raw,60)[0];sections=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
for i in range(struct.unpack_from('<H',raw,pe+6)[0]):
 _,va,size,offset=struct.unpack_from('<4I',raw,sections+i*40+8)
 address=0xaa2454-0x400000
 if va<=address and address+204000<=va+size:
  table=ROOT/'build/trait-draws-random-table.bin';table.write_bytes(raw[offset+address-va:offset+address-va+204000]);break
else:raise RuntimeError('Table not mapped')
if digest(table)!='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0':raise RuntimeError('Unexpected table')
output=ROOT/'build/trait-draws.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/trait_draws.c','-o','build/trait_draws_oracle.exe'])
run([ODIN,'build','tools/check_trait_draws','-o:speed','-out:build/check_trait_draws'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/trait_draws_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed trait draws' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_trait_draws'),str(output),str(table)])
cases,draws,fast,wraps,double_draws=map(int,text.split());assert cases==2*3*32*8*256 and draws>0 and wraps>0 and fast>0 and double_draws>0
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_trait_draws.odin','src/sim/penalty/working_after_f5.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_earlier.odin','src/sim/penalty/penalty.odin','src/sim/random/stream.odin','src/sim/numeric/dyadic.odin','tools/penalty_oracle/trait_draws.c','tools/check_trait_draws/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_trait_draws.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EE503..0x006EE72D','phases':['0x006EE61C','0x006EE72D'],'cases':cases,'comparisons':cases*42,'mismatches':0,'random_draws':draws,'random_wraps':wraps,'fast_paths':fast,'two_draw_cases':double_draws,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'random_table_sha256':digest(table),'limitations':['Isolated fragment; continuous prefix integration is a separate check','Non-null staff/link records; other record present on every original dereference path; phases restart at identical state','Original random helper executes with injected state; the call wrapper records its return without replacing its algorithm','Flag20000 is evaluated before flag40; bounds20 and25 and both results are recorded','Private entry fixture supplies the original register/frame inputs; game files unchanged','Finite inputs bounded to zero or 2^-120<=abs(value)<=2^120, including signed zeros; no subnormal/NaN/infinite input claims','Three phases restart from identical inputs/state; no live match call-order claim']}
(ROOT/'research/experiments/trait-draws-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches','random_draws','random_wraps']}))
