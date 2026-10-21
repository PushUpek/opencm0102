#!/usr/bin/env python3
"""Compare original action prefix, stack/register contract, writes and RNG."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=12288;ROW=540
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_prefix.py'])
 exe=ROOT/'build/action_prefix_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_prefix.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/'build'/f'action-prefix-{v}.bin' for v in ['original','repeat']]
 for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();run([ODIN,'build','tools/check_action_prefix','-out:build/check_action_prefix']);checker=ROOT/'build/check_action_prefix';args=[str(checker),str(paths[0]),str(ROOT/'build/random-table.bin')];output,_=run(args);print(output,flush=True)
 counts=dict(accepted=0,rejected=0,side_helper_calls=0,zero_bounds=0,counter_wraps=0,argument_high_bytes=0);selected={};bounds=set();controls=set()
 for k in range(N):
  start=12+k*ROW;b=raw[start:start+ROW];pc,active,arg,side=struct.unpack_from('<4I',b,4);normal=struct.unpack_from('<I',b,424)[0];helper=struct.unpack_from('<I',b,420)[0];bound=struct.unpack_from('<i',b,508)[0];result=struct.unpack_from('<i',b,512)[0];controls.add((pc,side));bounds.add(bound)
  assert normal==active and helper==int(active and arg&255!=0)
  counts['accepted' if active else 'rejected']+=1;counts['side_helper_calls']+=helper;counts['zero_bounds']+=bound==0;counts['argument_high_bytes']+=arg>255
  if helper and b[56+side]>245:counts['counter_wraps']+=1
  if not active:selected.setdefault('rejected',start)
  if helper and any(b[60+i*4:64+i*4]!=b[260+i*4:264+i*4] for i in range(40)):selected.setdefault('helper',start)
  if active:selected.setdefault('active',start)
  if bound:selected.setdefault('draw',start)
 assert len(controls)==6 and all(counts.values()) and len(selected)==4
 a=selected['active'];h=selected['helper'];d=selected['draw'];z=selected['rejected']
 changed_i=next(i for i in range(40) if raw[h+60+i*4:h+64+i*4]!=raw[h+260+i*4:h+264+i*4])
 tests=[('exit',a+424),('stack_delta',a+428),('EBX',a+432),('EBP',a+436),('EDI',a+440),('known_frame',a+444+0x20),('counter',h+58),('player_field',h+260+changed_i*4),('helper_calls',h+420),('RNG_final',d+44),('RNG_site',d+500),('RNG_depth',d+504),('RNG_bound',d+508),('RNG_result',d+512),('RNG_before',d+516),('RNG_after',d+528),('rejected_exit',z+424)]
 bad=ROOT/'build/action-prefix-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,off in tests:
  with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
  p=subprocess.run([str(checker),str(bad),str(ROOT/'build/random-table.bin')],capture_output=True,text=True)
  with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['src/sim/geometry/action_prefix.odin','src/sim/geometry/action_side_adjust.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/penalty_oracle/action_prefix.c','tools/penalty_oracle/run_action_prefix.py','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/check_action_prefix/main.odin','tools/choice_audit/action_prefix.py','tools/choice_audit/decision_execution.py','research/functions/decision-execution-static.json']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='0070EC80',end_exclusive='0070ED1F',rejection='real callee RET4 at 00710267',cases=N,RNG_events=N,precision=[24,53,64],mismatches=0,counts=counts,bounds=sorted(bounds),baseline_observed_identical=True,repeat_identical=True,actual_stack_and_nonvolatile_preservation=True,known_frame_bytes_compared=True,only_allowed_arena_writes=True,x87_cw_top_preserved=True,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(ROOT/'build/random-table.bin'),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Isolated constructed prefix, not the rest of 0070EC80 or live action.','Finite f32 +4D magnitude <=2^31; low signed word consumes original ftol output.','Selected +1A2 uses established side-adjust domain and actual factor2.25.','Only initialized frame bytes and meaningful register outputs exported; no arbitrary scratch/flags or general x87 status claim.'])
 (ROOT/'research/experiments/action-prefix-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','checker_output')}))
 # These are exact duplicate/temporary test artifacts; retain the original corpus.
 paths[1].unlink();bad.unlink()
if __name__=='__main__':main()
