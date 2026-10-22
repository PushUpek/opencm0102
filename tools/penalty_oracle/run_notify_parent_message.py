#!/usr/bin/env python3
"""Route-0 parent traversal and preparation; manager-free ancestors only."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_message import audit as message_audit
from run_notify_gate import audit as gate_audit

def main():
 a={'message':message_audit(),'gate':gate_audit()}
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_parent_message.c','-o','build/notify_parent_message_oracle.exe'])
 paths=[ROOT/'build'/f'notify-parent-message-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_parent_message_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*350
 run([ODIN,'build','tools/check_notify_parent_message','-o:none','-out:build/check_notify_parent_message']);checker=ROOT/'build/check_notify_parent_message';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(4096):
  b=raw[12+k*350:12+(k+1)*350];produced=struct.unpack_from('<I',b,68)[0];kind=struct.unpack_from('<I',b,8)[0]
  counts['produced_'+str(produced)]+=1;counts['scenario_'+str(k%8)]+=1;counts['length_'+str(k//8%4+1)]+=1;counts['step_'+str(3 if k//32%2 else 1)]+=1
  counts['rejected_reaction_type']+=not produced and kind==77
  selected.setdefault((k%8,kind),k)
 assert counts['produced_1']==2048 and counts['produced_0']==2048 and counts['rejected_reaction_type']==512
 bad=ROOT/'build/notify-parent-message-mutated.bin';mutations={}
 for scenario in range(8):
  k=scenario
  for name,offset in [('capture',68),('parameter',133),('date',333),('tail',349)]:
   mutated=bytearray(raw);mutated[12+k*350+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,p.stdout,p.stderr);mutations[f'{scenario}_{name}']=True
 for step in [1,3]:
  for length in range(1,5):
   k=1+(length-1)*8+(32 if step==3 else 0)
   mutated=bytearray(raw);start=12+k*350;slot=(length-1)*step%4
   struct.pack_into('<I',mutated,start+96+slot*8,24);struct.pack_into('<I',mutated,start+100+slot*8,0xfffffff0)
   if slot==0:struct.pack_into('<I',mutated,start+72,24)
   bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(step,length,p.stdout,p.stderr);mutations[f'cycle_{step}_{length}']=True
   if length>1:
    mutated=bytearray(raw);struct.pack_into('<I',mutated,start+100,100)
    bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3;mutations[f'unsafe_link_{step}_{length}']=True
 sources=['src/sim/records/notify_parent_message.odin','src/sim/records/notify_message.odin','src/sim/records/notify_gate.odin','src/sim/records/club_notify_parent.odin','src/sim/records/club_date_selector.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_parent_message/main.odin','tools/penalty_oracle/notify_parent_message.c','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_message_types.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/run_notify_parent_message.py','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-message-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,real_original_gate_resolver_constructor_setters=True,dispatcher_arguments_checked=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,source_and_manager_fixture_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Present source, route low byte zero, bounded parent gate with manager-free ancestors; direct-root resolver for admitted cases, 16 admitted nonreaction event types.','Rejected gate ignores reaction type77; admitted category12 remains excluded.','00786090 dispatcher is replaced by capture boundary; no message is enqueued.','Ancestor-manager gate and parent resolver composition, actual route0 queue, full expiry/cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-parent-message-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','audit','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
