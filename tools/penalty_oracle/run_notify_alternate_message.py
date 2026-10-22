#!/usr/bin/env python3
"""Continuous gate, alternate recipient/flag mutations and message preparation."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_message import audit as message_audit
from run_club_notify_manager import audit as manager_audit
from run_club_alternate import audit as alternate_audit

def main():
 a={'message':message_audit(),'policy':manager_audit(),'resolver':alternate_audit()}
 a['resolver']['native_patches']='Only diagnostics/RNG, dispatcher capture, and transparent call observer at 00787618; parent/alternate and flag read bodies unchanged.'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_alternate_message.c','-o','build/notify_alternate_message_oracle.exe'])
 paths=[ROOT/'build'/f'notify-alternate-message-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_alternate_message_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+1312*466
 run([ODIN,'build','tools/check_notify_alternate_message','-o:none','-out:build/check_notify_alternate_message']);checker=ROOT/'build/check_notify_alternate_message';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(1312):
  b=raw[12+k*466:12+(k+1)*466];produced=struct.unpack_from('<I',b,68)[0];token,reads=struct.unpack_from('<2I',b,200);selected,profile=struct.unpack_from('<2I',b,208)
  expected=profile!=12
  expected_token=0 if not expected else 2 if profile in [0,3] or profile==8 and selected==0 else 1
  assert (produced,token,reads)==(int(expected),expected_token,int(expected)),(k,produced,token,reads)
  counts['produced_'+str(produced)]+=1;counts['manager_'+str(token)]+=1;counts['profile_'+str(profile)]+=1
  for j in range(4):
   expected_flag=0 if j==0 and profile in [2,4,5,13] or j==1 and profile==13 else (j+1)*37
   assert b[240+j]==expected_flag,(k,j)
   counts['flag_changed_node_'+str(j)]+=b[240+j]!=b[236+j]
 assert counts['produced_1']==1230 and counts['produced_0']==82 and counts['manager_1']==1065 and counts['manager_2']==165
 assert counts['flag_changed_node_0']==246 and counts['flag_changed_node_1']==82
 bad=ROOT/'build/notify-alternate-message-mutated.bin';mutations={}
 for selected in [1,81]:
  for profile in range(16):
   k=selected*16+profile
   for name,offset in [('capture',68),('resolved_manager',200),('flag_read_count',204),('flag0',240),('flag1',241),('flag2',242),('flag3',243),('parameter',249),('date',449),('tail',465)]:
    mutated=bytearray(raw);mutated[12+k*466+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(selected,profile,name,p.stdout,p.stderr);mutations[f'{selected}_{profile}_{name}']=True
 sources=['src/sim/records/notify_manager_message.odin','src/sim/records/notify_message.odin','src/sim/records/club_notify_manager.odin','src/sim/records/club_manager_resolver.odin','src/sim/records/club_alternate.odin','src/sim/records/club_date_selector.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_alternate_message/main.odin','tools/penalty_oracle/notify_alternate_message.c','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_message_types.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/club_notify_manager_relocations.inc','tools/penalty_oracle/club_alternate_relocations.inc','tools/penalty_oracle/club_alternate_pairs.inc','tools/penalty_oracle/run_notify_alternate_message.py','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/run_club_notify_manager.py','tools/penalty_oracle/run_club_alternate.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-message-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json','research/functions/club-notify-manager-static.json','research/functions/club-alternate-static.json']
 report=dict(target_sha256=TARGET,cases=1312,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,continuous_gate_policy_resolver_flag_read_preparation=True,flag_read_argument_observed=True,dispatcher_arguments_checked=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,all_source_writes_restricted_to_flags244=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Four allocated clubs, two manager rows; original tuple (club,1,1,null,0), count32/lo8/hi32.','All 82 pair slots with 16 profiles; initialized eligible nation/link IDs, bounded safe targets and flags.','Observer at 00787618 records the manager argument then tail-enters unchanged 005FD210; its return value remains discarded.','00786090 is a capture boundary, no queue write. Admitted category12, full expiry/cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-alternate-message-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','audit','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
