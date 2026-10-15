#!/usr/bin/env python3
"""Verify original match mask readers and their composition with the penalty."""
import json,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
files=sorted((ROOT/'game/Data').glob('*.pct'));snapshots={p:digest(p) for p in files}
# Distinct tactics on each side expose table/side swaps.
pairs=[(p,files[(i+13)%len(files)]) for i,p in enumerate(files)]
bundle=ROOT/'build/match-positions.bundle';output=ROOT/'build/match-positions.bin'
bundle.write_bytes(struct.pack('<I',len(pairs))+b''.join(struct.pack('<I',p.stat().st_size)+p.read_bytes() for pair in pairs for p in pair))
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/match_positions.c','-o','build/match_positions_oracle.exe'])
run([ODIN,'build','tools/check_match_positions','-o:speed','-out:build/check_match_positions'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/match_positions_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if f'completed {len(pairs)} match position pairs' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_match_positions'),str(bundle),str(output)])
counts=list(map(int,text.split()));assert counts==[len(pairs),len(pairs)*2*256*256*3,len(pairs)*3*16*2*11*4]
if digest(original)!=TARGET or any(digest(p)!=h for p,h in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/match/positions.odin','src/legacy/tactics/pct.odin','src/sim/penalty/compute.odin','src/sim/penalty/base.odin','src/sim/penalty/penalty.odin','tools/check_match_positions/main.odin','tools/penalty_oracle/match_positions.c','tools/penalty_oracle/full.c','tools/penalty_oracle/base.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_match_positions.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'tactic_pairs':counts[0],'reader_comparisons':counts[1],'penalty_comparisons':counts[2],'mismatches':0,'original_readers':['0x006C38C0','0x006C38F0','0x006C3920'],'original_penalty_interval':'0x006EECBE..0x006EF5D7','sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'original_tactics_sha256':{str(p.relative_to(ROOT)):h for p,h in snapshots.items()},'limitations':['Synthetic match context, not a captured live match','Embedded tactic pointers initialized by harness, not full 0x006B7F20','Penalty tests use valid slots; readers exhaust all signed slot bytes independently','Only valid sides 0 and 1; no claim for arbitrary memory reads','PCT stored masks used; loader and grid edits covered by separate experiments','No attribute refresh or later derived-field processing']}
(ROOT/'research/experiments/match-positions-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:report[k] for k in ['tactic_pairs','reader_comparisons','penalty_comparisons','mismatches']}))
