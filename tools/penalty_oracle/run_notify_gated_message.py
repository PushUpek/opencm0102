#!/usr/bin/env python3
"""Continuous route-0 gate and preparation, dispatcher capture only."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_message import audit as message_audit
from run_notify_gate import audit as gate_audit

def main():
 a={'message':message_audit(),'gate':gate_audit()}
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_gated_message.c','-o','build/notify_gated_message_oracle.exe'])
 paths=[ROOT/'build'/f'notify-gated-message-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_gated_message_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*318
 run([ODIN,'build','tools/check_notify_gated_message','-o:none','-out:build/check_notify_gated_message']);checker=ROOT/'build/check_notify_gated_message';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(4096):
  b=raw[12+k*318:12+(k+1)*318];produced=struct.unpack_from('<I',b,68)[0];kind=struct.unpack_from('<I',b,8)[0]
  counts['produced_'+str(produced)]+=1;counts['scenario_'+str(k%8)]+=1
  counts['rejected_reaction_type']+=not produced and kind==77
  selected.setdefault((k%8,kind),k)
 assert counts['produced_1']==2048 and counts['produced_0']==2048 and counts['rejected_reaction_type']==512
 bad=ROOT/'build/notify-gated-message-mutated.bin';mutations={}
 for scenario in range(8):
  k=scenario
  for name,offset in [('capture',68),('parameter',101),('date',301),('tail',317)]:
   mutated=bytearray(raw);mutated[12+k*318+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,p.stdout,p.stderr);mutations[f'{scenario}_{name}']=True
 sources=['src/sim/records/notify_gated_message.odin','src/sim/records/notify_message.odin','src/sim/records/notify_gate.odin','src/sim/records/club_date_selector.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_gated_message/main.odin','tools/penalty_oracle/notify_gated_message.c','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_message_types.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/run_notify_gated_message.py','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-message-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,real_original_gate_resolver_constructor_setters=True,dispatcher_arguments_checked=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,source_and_manager_fixture_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Present source, route low byte zero, direct-root gate/resolver domain, 16 admitted nonreaction event types.','Rejected gate ignores reaction type77; admitted category12 remains excluded.','00786090 dispatcher is replaced by capture boundary; no message is enqueued.','Parent gate/resolver composition, actual route0 queue, full expiry/cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-gated-message-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','audit','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
