#!/usr/bin/env python3
"""Original full choice diagnostic replay from actual held-entry read records."""
import json,struct,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest
assert digest(ROOT/'game/cm0102.exe')==TARGET
label=sys.argv[1];case=int(sys.argv[2]);assert label.replace('-','').isalnum() and 0<=case<1000
prefix=ROOT/'build'/f'{label}-{case}'
bundle=json.loads(prefix.with_suffix('.snapshot.json').read_text());entry=next(r for r in map(json.loads,(ROOT/'build'/f'{label}.jsonl').read_text().splitlines()) if r['event']=='decision_entry' and r['call']==case)
loader=(ROOT/'tools/penalty_oracle/main.c').read_text().replace('VirtualAlloc(NULL,nt->OptionalHeader.SizeOfImage,MEM_RESERVE|MEM_COMMIT','VirtualAlloc((void*)0x20000000,nt->OptionalHeader.SizeOfImage,MEM_RESERVE|MEM_COMMIT');(ROOT/'build/choice_snapshot_loader.h').write_text(loader)
shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0].replace('#include "main.c"','#include "choice_snapshot_loader.h"');(ROOT/'build/choice_snapshot_shared.h').write_text(shared)
rows=list(map(json.loads,(ROOT/'build'/f'{label}.jsonl').read_text().splitlines()));exit=next(r for r in rows if r['event']=='decision_exit' and r['call']==case)
frame=bytes.fromhex(entry['frame_hex']);assert frame[0x2bc]!=4
outputs=sum(frame[o]<<(j*8) for j,o in enumerate((0x8c,0x54,0x94,0x98)))
source=entry['subject']-entry['match'];after=bytes.fromhex(exit['match_hex']);word=(struct.unpack_from('<H',after,source+0x29)[0]-70)&65535
observed=bytes.fromhex(exit['draws_hex']);first=next(struct.unpack_from('<IIIii6I',observed,o) for o in range(0,len(observed),44) if struct.unpack_from('<I',observed,o)[0]==0x6c6ac1)
header=[entry['match'],word,*first[5:8],entry['cw'],outputs,0,0,0]
raw=bytearray(struct.pack('<10I',*header)+struct.pack('<I',len(bundle['records'])))
for r in bundle['records']:raw+=struct.pack('<II',r['address'],r['size'])+bytes.fromhex(r['hex'])
records=prefix.with_suffix('.native-input.bin');records.write_bytes(raw);exe=ROOT/'build/replay_choice_snapshot.exe'
run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/replay_choice_snapshot.c','-o',str(exe)])
win=lambda p:'Z:'+str(p).replace('/','\\');output=prefix.with_suffix('.native-stages.json');stdout,stderr=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(records),win(output)]);print(stdout,stderr);print(output.read_text())

native=json.loads(output.read_text())
# The full frame may receive a corridor update before choice. Use the verified
# actual exit byte; this diagnostic requires the normal (non-attack-box) path.
actual_frame=bytes.fromhex(exit['frame_hex']);original=bytes.fromhex(entry['match_hex']);side=original[source+0x27];x,y=original[source+0x102:source+0x104];assert not (2<=x<=6 and ((side==0 and 10<=y<=11) or (side==1 and 0<=y<=1)))
factor=struct.unpack_from('<b',actual_frame,0x49)[0]+struct.unpack_from('<b',actual_frame,0x27)[0]+4
scaled=int(native['score']*factor/5);assert scaled==struct.unpack_from('<i',actual_frame,0x30)[0]
assert native['selected']==struct.unpack_from('<I',actual_frame,0x58)[0]
report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,label=label,case=case,native_choice_score=native['score'],native_choice_selected=native['selected'],native_scaled_score=scaled,live_scaled_score=struct.unpack_from('<i',actual_frame,0x30)[0],baseline_observer_equal=True,scope='Diagnostic reconstruction of held raw records for this normal dispatcher path; not a new live invocation.',snapshot_sha256=digest(prefix.with_suffix('.snapshot.json')),stages_sha256=digest(output),sources_sha256={s:digest(ROOT/s) for s in ['tools/penalty_oracle/replay_choice_snapshot.c','tools/penalty_oracle/replay_choice_snapshot.py','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc']})
(ROOT/'research/experiments'/f'{label}-{case}-native-replay.json').write_text(json.dumps(report,indent=2)+'\n')
