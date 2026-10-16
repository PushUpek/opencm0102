#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/club-graph.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_graph.c','-o','build/club_graph_oracle.exe'])
run([ODIN,'build','tools/check_club_graph','-o:speed','-out:build/check_club_graph'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/club_graph_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed club graph' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_club_graph'),str(output)])
cases=int(text);assert cases==49152
comparisons=cases*3
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/club_graph.odin','src/legacy/match/source_selection.odin','research/experiments/club-graph-static.json','tools/penalty_oracle/club_graph.c','tools/check_club_graph/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_club_graph.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'functions':['0x00600A50', '0x008982B0', '0x00897590'],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Acyclic graph of132 club slots, up to2 parent steps; non-null country records and valid session indices; null/mismatched human context, duplicate staff IDs at distinct pointers; no game diagnostic paths', 'Standalone resolver/row/slot composition; full float/int16 pipeline with graph inputs remains separate', 'Null club/country diagnostics, invalid session indices and cycles excluded from original execution; model rejects invalid snapshots', 'Original game file unchanged']}
(ROOT/'research/experiments/club-graph-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
