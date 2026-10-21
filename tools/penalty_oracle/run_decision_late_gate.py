#!/usr/bin/env python3
"""Compare the full late decision block, both exit boundaries and original RNG."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=24576
FIXED=2148
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/decision_late_gate.py'])
 shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0].replace('static Patch patches[128];','static Patch patches[192];').replace('if(patch_count>128)','if(patch_count>192)')
 (ROOT/'build/decision_choice_shared.h').write_text(shared)
 exe=ROOT/'build/decision_late_gate_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_late_gate.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/'build'/f'decision-late-gate-{label}.bin' for label in ['original','repeat']]
 for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();assert struct.unpack_from('<4I',raw)==(0x31474c44,N,768,44)
 run([ODIN,'build','tools/check_decision_late_gate','-out:build/check_decision_late_gate']);checker=ROOT/'build/check_decision_late_gate';args=[str(checker),str(paths[0]),str(ROOT/'build/random-table.bin')];output,_=run(args);print(output,flush=True)
 pos=16;rows=[];sites={};exits={};fixtures=contexts=adjusted=0;early_case=adjusted_case=context_case=rng_case=None;bound_signs={'negative':0,'zero':0,'positive':0}
 for k in range(N):
  start=pos;row=struct.unpack_from('<14I',raw,pos);assert row[0]==k;pos+=FIXED;draw=pos;pos+=44*row[7];rows.append((start,draw,row));exits[f'{row[4]:08X}']=exits.get(f'{row[4]:08X}',0)+1
  fc,cc=struct.unpack_from('<2I',raw,start+2140);assert fc<=1 and cc<=1;fixtures+=fc;contexts+=cc
  if cc and context_case is None:context_case=start
  if row[4]==0x7139cb:
   assert row[5:7]==(0xfffffffc,1)
   if early_case is None:early_case=start
  else:assert row[4]==0x711a87 and row[5:7]==(0,0)
  before=struct.unpack_from('<I',raw,start+56+0x14)[0];after=struct.unpack_from('<I',raw,start+824+0x14)[0]
  if before!=after:
   assert (after-before)&0xffffffff==4000;adjusted+=1
   if adjusted_case is None:adjusted_case=start
  for j in range(row[7]):
   site,depth,candidate,bound,result=struct.unpack_from('<IIIii',raw,draw+j*44);sites[f'{site:08X}']=sites.get(f'{site:08X}',0)+1;bound_signs['negative' if bound<0 else 'zero' if bound==0 else 'positive']+=1
   if rng_case is None:rng_case=draw+j*44
 assert pos==len(raw) and all(x is not None for x in [early_case,adjusted_case,context_case,rng_case]);assert all(sites.get(s) for s in ['00711921','007119B5','007119BE']) and all(bound_signs.values());assert sites.get('0090D06E',0)==0  # all bounds here are signed bytes, 10 or 20
 s=rows[0][0];a=adjusted_case;e=early_case;c=context_case;d=rng_case
 tests=[('early_exit',e+16),('stack_delta',e+20),('pushed_argument',e+24),('EBX',c+12),('full_frame',s+824+0x24),('context4a',c+824+0x4a),('context6f',c+824+0x6f),('frame14',a+824+0x14),('frame5f',a+824+0x5f),('helper_call',c+2140),('context_call',c+2144),('RNG_final',c+44),('RNG_site',d),('RNG_bound',d+12),('RNG_result',d+16),('RNG_before',d+20),('RNG_after',d+32)]
 bad=ROOT/'build/decision-late-gate-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,offset in tests:
  with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
  try:
   p=subprocess.run([str(checker),str(bad),str(ROOT/'build/random-table.bin')],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
  finally:
   with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
 sources=['src/sim/geometry/position_predicates.odin','src/sim/records/external_lookup.odin',*[str(p.relative_to(ROOT)) for p in (ROOT/'src/sim/random').glob('*.odin')],'tools/penalty_oracle/decision_late_gate.c','tools/penalty_oracle/run_decision_late_gate.py','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','src/sim/geometry/decision_late_gate.odin','src/sim/geometry/score_context.odin','src/sim/records/decision_eligibility.odin','tools/check_decision_late_gate/main.odin','tools/choice_audit/decision_late_gate.py','research/functions/decision-late-gate-static.json']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007118EA',end_exclusive='00711A87',early_exit='007139CB',cases=N,precision=[24,53,64],mismatches=0,baseline_observed_identical=True,repeat_identical=True,full_arena_preserved=True,diagnostic_state_preserved=True,x87_cw_top_preserved=True,sites=sites,bound_signs=bound_signs,exits=exits,fixture_calls=fixtures,context_calls=contexts,score_adjustments=adjusted,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(ROOT/'build/random-table.bin'),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Constructed isolated original-code corpus, not continuous integration or live.','Original 007139CB is a stop boundary carrying PUSH 1 and ESP-4; downstream 0070EC80 is not executed.','Late block uses a valid direct ordinary club/competition and calendar row; independent 32768-case eligibility corpus covers broader parent/owner graphs.','Port returns full frame, EBX, ordered RNG and exit stack contract; scratch EAX/ECX/EDX/EDI and their flags are not exported.','Source coordinates restricted to valid pitch, side 0/1; valid required pointer/table graph and masked nearest-even x87.'])
 (ROOT/'research/experiments/decision-late-gate-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','checker_output']}))
if __name__=='__main__':main()
