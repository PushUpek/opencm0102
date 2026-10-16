#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/club-alias.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_alias.c','-o','build/club_alias_oracle.exe'])
run([ODIN,'build','tools/check_club_alias','-o:speed','-out:build/check_club_alias'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/club_alias_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed club alias' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_club_alias'),str(output)])
cases=int(text);assert cases==83*2*15*16
comparisons=cases*4
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/club_alias.odin','research/structures/club-alias-table.json','tools/penalty_oracle/club_alias.c','tools/check_club_alias/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_club_alias.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'functions':['0x00540A50'],'alias_pairs':82,'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Standalone alias function; general club-parent and caller integration remain separate','Runtime82 ID pairs are injected; both directions, first-match priority, output flag preservation and alias-byte clearing are compared','Non-null club only; country nullable; diagnostic logging excluded','Return index decoded modulo2^32 from original581-byte pointer arithmetic; original function does not bounds-check the returned index','All82 pairs, unmatched IDs, overlapping/duplicate IDs, country/enable gates, sentinel-1/-2 and zero IDs; original game file unchanged']}
(ROOT/'research/experiments/club-alias-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
