#!/usr/bin/env python3
"""Exhaustively compare the Odin reference-point port with original x86."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run

original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE hash')
(ROOT/'build').mkdir(exist_ok=True)
exe=ROOT/'build/reference_oracle.exe'
output=ROOT/'build/reference-original.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/reference.c','-o',str(exe)])
_,log=run([WINE,'--bottle','cm01-02','--no-update','--no-gui','--workdir',str(ROOT),str(exe),str(original),'Z:'+str(output).replace('/','\\')])
if 'exception' in log.lower() or 'page fault' in log.lower() or 'completed 192048 original reference points' not in log:raise RuntimeError(log)
if output.stat().st_size!=192048*4:raise RuntimeError('Wrong output size')
text,_=run([ODIN,'run','tools/check_tactic_reference','--',str(output)])
if 'Matched 192048 original reference points' not in text:raise RuntimeError(text)
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/tactics/reference.odin','tools/check_tactic_reference/main.odin','tools/penalty_oracle/reference.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_reference.py','tools/penalty_oracle/run.py']
report={'tested_at':datetime.now(timezone.utc).isoformat(),'original_sha256':TARGET,'function':'0x005B7E60','masks':'all valid masks in 0..8191, including combinations and bit 0x1000','states':[0,1],'cells':12,'comparisons':192048,'mismatches':0,'output_sha256':digest(output),'sources':{p:digest(ROOT/p) for p in paths},'limitations':['Isolated original functions; no game entrypoint','Grid classifier, tie-breaking and UI state labels remain separate work']}
(ROOT/'research/experiments/tactic-reference-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(text.strip())
