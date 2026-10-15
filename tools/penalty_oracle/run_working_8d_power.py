#!/usr/bin/env python3
"""Validate the bounded nonlinear Odin port against actual original x86 outputs."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working-8d-power-extended.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_8d_power_extended.c','-o','build/working_8d_power_extended_oracle.exe'])
run([ODIN,'build','tools/check_working_8d_power','-o:speed','-out:build/check_working_8d_power'])
# Verify the existing original-only baseline before reusing it, or regenerate it.
reference=ROOT/'research/experiments/working-8d-power-original-result.json'
baseline=ROOT/'build/working-8d-power-original.bin'
if not reference.exists() or not baseline.exists() or digest(baseline)!=json.loads(reference.read_text())['output_sha256']:
 run(['python3','tools/penalty_oracle/run_working_8d_power_original.py'])
baseline_count,_=run([str(ROOT/'build/check_working_8d_power'),str(baseline)])
assert int(baseline_count)==393216
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_8d_power_extended_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working 8d power extended' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_8d_power'),str(output),'extended'])
count=int(text);assert count==3*(65536+12*65536+15*2049+131072)*2
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_power.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_working_8d_power/main.odin','tools/penalty_oracle/working_8d_power_extended.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working_8d_power.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006ECCB6..0x006ECCEF','original_extended_executions':count,'comparisons':count+int(baseline_count),'mismatches':0,'baseline_comparisons':int(baseline_count),'extended_comparisons':count,'precisions':[24,53,64],'method':'Original x86 with real CRT pow helpers; final binary32 bit patterns vs deterministic Q96 Odin model','corpus':['Baseline 65536 float32 inputs','12 exponent bands with 65536 samples each','2049 neighboring floats around 16+k^4 for k=1..15','131072 independently mixed input bit patterns','Both high flags 0/1 in each precision'],'sources_sha256':{p:digest(ROOT/p) for p in paths},'baseline_output_sha256':digest(baseline),'output_sha256':digest(output),'limitations':['Bounded finite float32 input [0,65536], nearest-even, masked exceptions, CRT mode 0','Q96 approximates the transcendental results before explicit 64-bit-significand rounding; internal 80-bit intermediates not compared','Finite corpus does not exhaust all supported float32 inputs or prove every hardware implementation of FYL2X/F2XM1','No general pow or NaN/Inf/negative-base handling; no live match']}
(ROOT/'research/experiments/working-8d-power-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':report['comparisons'],'mismatches':0}))
