#!/usr/bin/env python3
"""Check actual006E2000 + actual006E2F20 on held D input-only context."""
import json,struct,subprocess
from pathlib import Path
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 stem=ROOT/'build/g2-d-coach';arena=Path(str(stem)+'-matrix-v4-arena.bin');args=Path(str(stem)+'-matrix-v4-args.bin')
 scores=Path(str(stem)+'-matrix-v4-port.bin');effects=Path(str(stem)+'-matrix-v4-effects.bin')
 native=ROOT/'build/coach_domestic_matrix_original.exe';checker=ROOT/'build/g2-check-coach-domestic-assignment'
 run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_domestic_matrix.c','-o',str(native)])
 run(['/opt/homebrew/bin/odin','build','tools/check_coach_domestic_assignment','-o:speed','-out:'+str(checker)])
 win=lambda p:'Z:'+str(p).replace('/','\\')
 outputs=[]
 for tag in ['validated','validated-repeat']:
  matrix=Path(str(stem)+'-assignment-'+tag+'-matrix.bin');trace=Path(str(stem)+'-assignment-'+tag+'-trace.bin')
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(arena),win(args),win(matrix),win(trace)])
  assert matrix.read_bytes()==scores.read_bytes(), 'Original whole scores/recovery/date differ from own port'
  outputs.append((matrix,trace))
 assert outputs[0][1].read_bytes()==outputs[1][1].read_bytes()
 command=[str(checker),str(args),str(scores),str(effects),str(outputs[0][1]),str(arena)]
 output,_=run(command);raw=outputs[0][1].read_bytes();positions=struct.unpack_from('<I',raw,8)[0]
 mutations=[]
 for at in [20,20+positions*4,28+positions*4,32+positions*4]:
  bad=bytearray(raw);bad[at]^=1;path=Path(str(stem)+'-assignment-mutated-'+str(at)+'.bin');path.write_bytes(bad)
  rejected=subprocess.run(command[:4]+[str(path),str(arena)],cwd=ROOT,capture_output=True,text=True)
  assert rejected.returncode==3 and 'mismatch' in rejected.stderr;mutations.append(at)
 # Independently check the production callback projection, including its own
 # matrix and selected staff tokens, against original indices/effects.
 projection=Path(str(stem)+'-assigned-projection.bin');b=projection.read_bytes();a=args.read_bytes()
 count=struct.unpack_from('<I',raw,4)[0];calls=struct.unpack_from('<I',raw,12)[0]
 assert struct.unpack_from('<4I',b)==(count,positions,calls,1)
 for col in range(positions):
  candidate=struct.unpack_from('<I',raw,20+col*4)[0]-1
  assert b[20+col*4:24+col*4]==a[(5+candidate)*4:(6+candidate)*4]
 assert b[100:108]==raw[20+positions*4:28+positions*4]
 assert b[16:20]==raw[28+positions*4:32+positions*4]
 own=scores.read_bytes()
 for candidate in range(count):
  for col in range(positions):assert b[108+(candidate*20+col)*4:112+(candidate*20+col)*4]==own[12+(candidate*positions+col)*43:16+(candidate*positions+col)*43]
 paths=[arena,args,scores,effects,projection,native,checker]+[p for pair in outputs for p in pair]
 sources=[ROOT/p for p in ['tools/penalty_oracle/coach_domestic_matrix.c','tools/penalty_oracle/coach_domestic_relocations.inc','tools/penalty_oracle/run_coach_domestic_assignment.py','tools/check_coach_domestic_assignment/main.odin','src/sim/geometry/coach_assignment.odin','src/sim/geometry/coach_domestic_score.odin','src/sim/match/loop_coach_rating.odin','src/sim/match/loop_coach_assignment.odin']]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,candidates=count,positions=positions,whole_rating_cases=count*positions,original_rating_calls=calls,mismatches=0,repeat_identical=True,control_word_and_top_preserved=True,selected_and_call_order_and_date_and_cache=True,production_projection_matches=True,mutations_detected=mutations,stdout=output,artifacts_sha256={str(p.relative_to(ROOT)):digest(p)for p in paths},sources_sha256={str(p.relative_to(ROOT)):digest(p)for p in sources},scope='Actual original006E2000 invoking actual original006E2F20, allocator adapters only. Input arena computed by the port from held D. Own computed matrix is compared to the original and supplies no native ratings to production. Warm recovery closure, unchanged native recovery rows and arena checked. Validates assignment/effects, not the whole coach continuation or G2 acceptance.')
 (ROOT/'research/experiments/coach-domestic-assignment-2026-11-10.json').write_text(json.dumps(report,indent=2)+'\n');print(output+'; repeat/CW/TOP/production projection/4 mutations PASS')
if __name__=='__main__':main()
