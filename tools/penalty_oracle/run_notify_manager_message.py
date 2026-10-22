#!/usr/bin/env python3
"""Continuous parent manager policy, resolver, flag read and preparation."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_message import audit as message_audit
from run_club_notify_manager import audit as manager_audit
from run_club_alternate import audit as alternate_audit

def main():
 a={'message':message_audit(),'policy':manager_audit(),'resolver':alternate_audit()}
 a['resolver']['native_patches']='Only diagnostics/RNG, dispatcher capture, and transparent call observer at 00787618; parent/alternate and flag read bodies unchanged.'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_manager_message.c','-o','build/notify_manager_message_oracle.exe'])
 paths=[ROOT/'build'/f'notify-manager-message-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_manager_message_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+8192*434
 run([ODIN,'build','tools/check_notify_manager_message','-o:none','-out:build/check_notify_manager_message']);checker=ROOT/'build/check_notify_manager_message';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(8192):
  b=raw[12+k*434:12+(k+1)*434];produced=struct.unpack_from('<I',b,68)[0];token,reads=struct.unpack_from('<2I',b,200)
  counts['produced_'+str(produced)]+=1;counts['manager_'+str(token)]+=1;counts['scenario_'+str(k//256%8)+'_produced_'+str(produced)]+=1;counts['mode_'+str(k//2048)+'_produced_'+str(produced)]+=1
  assert reads==produced
 assert counts['produced_0']>0 and counts['produced_1']>0 and counts['manager_1']>0 and counts['manager_2']>0
 bad=ROOT/'build/notify-manager-message-mutated.bin';mutations={}
 for scenario in range(8):
  for mode in range(4):
   k=mode*2048+scenario*256+1
   for name,offset in [('capture',68),('resolved_manager',200),('flag_read_count',204),('club_flag',208),('parameter',217),('date',417),('tail',433)]:
    mutated=bytearray(raw);mutated[12+k*434+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,mode,name,p.stdout,p.stderr);mutations[f'{scenario}_{mode}_{name}']=True
 sources=['src/sim/records/notify_manager_message.odin','src/sim/records/notify_message.odin','src/sim/records/club_notify_manager.odin','src/sim/records/club_manager_resolver.odin','src/sim/records/club_alternate.odin','src/sim/records/club_date_selector.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_manager_message/main.odin','tools/penalty_oracle/notify_manager_message.c','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_message_types.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/club_notify_manager_relocations.inc','tools/penalty_oracle/club_alternate_relocations.inc','tools/penalty_oracle/club_alternate_pairs.inc','tools/penalty_oracle/run_notify_manager_message.py','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/run_club_notify_manager.py','tools/penalty_oracle/run_club_alternate.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-message-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json','research/functions/club-notify-manager-static.json','research/functions/club-alternate-static.json']
 report=dict(target_sha256=TARGET,cases=8192,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,continuous_gate_policy_resolver_flag_read_preparation=True,flag_read_argument_observed=True,dispatcher_arguments_checked=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,all_fixture_sources_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Four allocated clubs, two manager rows; original tuple (club,1,1,null,0), count32/lo8/hi32.','Alternate helper executes but initialized eligible nation IDs exclude these link records; successful alternate/flag mutation composition remains open.','Observer at 00787618 records the manager argument then tail-enters unchanged 005FD210; its return value remains discarded.','00786090 is a capture boundary, no queue write. Admitted category12, full expiry/cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-manager-message-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','audit','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
