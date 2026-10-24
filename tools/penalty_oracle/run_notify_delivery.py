#!/usr/bin/env python3
"""Continuous route-0 gate, preparation and actual private ring delivery."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_message import audit as message_audit
from run_notify_gate import audit as gate_audit
from run_notify_queue import audit as queue_audit

def main():
 a={'message':message_audit(),'gate':gate_audit(),'queue':queue_audit()}
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_delivery.c','-o','build/notify_delivery_oracle.exe'])
 paths=[ROOT/'build'/f'notify-delivery-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_delivery_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*351
 run([ODIN,'build','tools/check_notify_delivery','-o:none','-out:build/check_notify_delivery']);checker=ROOT/'build/check_notify_delivery';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(4096):
  b=raw[12+k*351:12+(k+1)*351];produced=struct.unpack_from('<I',b,68)[0];kind=struct.unpack_from('<I',b,8)[0]
  counts['produced_'+str(produced)]+=1;counts['scenario_'+str(k%8)]+=1
  counts['rejected_reaction_type']+=not produced and kind==77
  selected.setdefault((k%8,kind),k)
 assert counts['produced_1']==2048 and counts['produced_0']==2048 and counts['rejected_reaction_type']==512
 bad=ROOT/'build/notify-delivery-mutated.bin';mutations={}
 for scenario in range(8):
  k=scenario
  for name,offset in [('capture',68),('next',116),('unread',120),('counter',124),('parameter',133),('date',333),('tail',350)]:
   mutated=bytearray(raw);mutated[12+k*351+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,p.stdout,p.stderr);mutations[f'{scenario}_{name}']=True
 sources=['src/sim/records/notify_delivery.odin','src/sim/records/notify_gated_message.odin','src/sim/records/notify_queue.odin','src/sim/records/notify_message.odin','src/sim/records/notify_gate.odin','src/sim/records/club_date_selector.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_delivery/main.odin','tools/penalty_oracle/notify_delivery.c','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_queue_post_relocations.inc','research/functions/notify-queue-post-static.json','research/functions/notify-queue-static.json','tools/penalty_oracle/notify_message_types.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/run_notify_delivery.py','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-message-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,real_original_gate_resolver_constructor_setters=True,actual_dispatcher_and_ring_writer=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,source_and_manager_fixture_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Present source, route low byte zero, direct-root gate/resolver domain, 16 admitted nonreaction event types.','Rejected gate ignores reaction type77; admitted category12 remains excluded.','Original 00786090/007861E0/00785D40 writes existing private 100-slot ring; Original postprocessor/renderer is reached for enabled manager flags; message2001 returns0.','Parent/alternate delivery composition, new partition and full expiry/cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-delivery-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','audit','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
