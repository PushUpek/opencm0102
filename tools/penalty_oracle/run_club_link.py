#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/club-link.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_link.c','-o','build/club_link_oracle.exe'])
run([ODIN,'build','tools/check_club_link','-o:speed','-out:build/check_club_link'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/club_link_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed club link' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_club_link'),str(output)])
cases=int(text);assert cases==65536
comparisons=cases*4
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/club_link.odin','src/legacy/match/club_alias.odin','src/legacy/match/source_selection.odin','src/sim/penalty/refresh_modifier.odin','tools/penalty_oracle/club_alias_fixture.h','research/structures/club-alias-table.json','tools/penalty_oracle/club_link.c','tools/check_club_link/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_club_link.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'functions':['0x004CF5F0','0x0053CE90'],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Actual alias function executes on fallback; compares selected link, signed low-byte adjustment and both independent flag side effects', 'Valid in-range staff rows/records; null staff is tested only for base lookup, where original guards it', 'Direct first/second, inverse alias first/second, forward alias ignored, invalid alias clears flag, country/enable gates, negative rows and nullable club', 'Standalone lookup/adjustment; full refresh is checked separately; original game file unchanged']}
(ROOT/'research/experiments/club-link-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
