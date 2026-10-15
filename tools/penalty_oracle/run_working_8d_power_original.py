#!/usr/bin/env python3
"""Capture the original nonlinear +0x8D outputs. This does NOT validate an Odin port."""
import json,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working-8d-power-original.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_8d_power.c','-o','build/working_8d_power_oracle.exe'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_8d_power_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working 8d power original' not in log:raise RuntimeError(log)
data=output.read_bytes();assert len(data)==3*65536*2*4
values=struct.unpack('<'+str(len(data)//4)+'I',data)
def input_bits(i):
 j=i&16383
 return [0x41800000+j,0x42000000-8192+j,0x47800000-16383+j,0x41800000+(j*1664525+1013904223)%0x6000001][i>>14]
for mode in range(3):
 for i in range(65536):
  assert values[(mode*65536+i)*2]==input_bits(i),'Passthrough mismatch'
if digest(original)!=TARGET:raise RuntimeError('Original changed')
differences={f'{a}/{b}':sum(values[(a*65536+i)*2+1]!=values[(b*65536+i)*2+1] for i in range(65536)) for a,b in [(0,1),(0,2),(1,2)]}
paths=['tools/penalty_oracle/working_8d_power.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working_8d_power_original.py','tools/penalty_oracle/run.py']
samples=[]
for i in [0,1,8192,16383,16384,24576,32768,49151,49152,65535]:
 samples.append({'input_bits':hex(input_bits(i)),'outputs_bits':[hex(values[(mode*65536+i)*2+1]) for mode in range(3)]})
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006ECCB6..0x006ECCEF','method':'Original x86 nonlinear fragment including actual 0x00945FF0 and CRT helpers','odin_port_validated':False,'original_executions':3*65536*2,'passthrough_checks':3*65536,'precision_index':[24,53,64],'precision_output_differences':differences,'samples':samples,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['This captures a reference corpus only; no claimed Odin equivalence','Positive finite input corpus in [16,65536], high flags 0/1, masked exceptions, nearest-even','CRT runtime mode 0; exceptional pow paths excluded','No live match']}
(ROOT/'research/experiments/working-8d-power-original-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'original_executions':report['original_executions'],'precision_output_differences':differences,'odin_port_validated':False}))
