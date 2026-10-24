#!/usr/bin/env python3
"""Continuous original expiry/history through real file I/O CRT adapters."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_injury_history import audit as history_audit
from run_recovery_expiry import audit as expiry_audit
from run_notify_message import audit as message_audit
from run_notify_gate import audit as gate_audit
from run_notify_queue import audit as queue_audit
from run_club_notify_manager import audit as manager_audit
from run_club_alternate import audit as alternate_audit

def audit():
 return dict(manager=manager_audit(),alternate=alternate_audit(),history=history_audit(),parent_bytes=expiry_audit(),message=message_audit(),gate=gate_audit(),queue=queue_audit(),composed_path='Original 0062E700 policy/history/message/queue, full RET8. Observer validates archive-before-notify-before-invalidation.')

def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/recovery_expiry_routed.c','-o','build/recovery_expiry_routed_oracle.exe'])
 paths=[ROOT/'build'/f'recovery-expiry-routed-{s}.bin' for s in ['original','repeat']];temp=ROOT/'build/recovery-expiry-routed-temp.dat';assert not temp.exists();win=lambda p:'Z:'+str(p).replace('/','\\');native=[]
 for p in paths:
  output,_=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/recovery_expiry_routed_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),win(temp)]);native.append(output);assert not temp.exists()
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+2624*1259 and native[0]==native[1]
 run([ODIN,'build','tools/check_recovery_expiry_routed','-o:none','-out:build/check_recovery_expiry_routed']);checker=ROOT/'build/check_recovery_expiry_routed';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(2624):
  b=raw[12+k*1259:12+(k+1)*1259];_,scenario,rid,limit,index,flag,club,lb,la,archives=struct.unpack_from('<10I',b);active=rid<limit and index!=0xffffffff;kind=b[102]
  assert archives==int(active and kind!=0x51)
  if active:assert struct.unpack_from('<I',b,71+14)[0]==0xffffffff and b[150]==255
  admitted=struct.unpack_from('<I',b,678)[0];assert admitted==int(active and kind!=0x51 and flag!=0 and club!=0 and k//4%8 in [0,1,3,4,7]);assert struct.unpack_from('<I',b,905)[0]==int(admitted and k//4%8==4);counts['notifications']+=admitted;counts['allocations']+=struct.unpack_from('<I',b,905)[0];counts['old_total_'+str(struct.unpack_from('<I',b,646)[0])]+=1
  counts['profile_'+str(k//4%8)+'_prepared']+=admitted
  counts['resolved_'+str(struct.unpack_from('<I',b,1255)[0])]+=1
  for j in range(4):counts['flag_changed_'+str(j)]+=b[1029+j]!=(j+1)*37
  counts['new_slot_copied']+=struct.unpack_from('<I',b,905)[0] and struct.unpack_from('<I',b,666)[0]!=struct.unpack_from('<I',b,917)[0]
  counts['scenario_'+str(scenario)]+=1;counts['archives']+=archives;counts['invalidations']+=active;counts['silent_type_51']+=active and kind==0x51;counts['id_exit']+=rid>=limit;counts['inactive_exit']+=rid<limit and index==0xffffffff
  name='archive' if archives else 'silent' if active else 'id_exit' if rid>=limit else 'inactive'
  selected.setdefault((scenario,name),k)
  if archives:
   target=struct.unpack_from('<i',b,71+24)[0]
   assert b[406+target:406+target+48]==b[102:150] # original pre-invalidation payload
 counts['prepared_without_queue']=counts['notifications']-counts['allocations']
 assert counts['invalidations']==1312 and counts['notifications']==386 and counts['allocations']==77 and counts['prepared_without_queue']==309
 assert counts['resolved_2']==154 and counts['resolved_1']==232 and counts['flag_changed_0']==155 and counts['flag_changed_1']==78
 bad=ROOT/'build/recovery-expiry-routed-mutated.bin';mutations={}
 for (scenario,name),k in selected.items():
  b=raw[12+k*1259:12+(k+1)*1259];target=struct.unpack_from('<i',b,71+24)[0] if name=='archive' else 0
  for field,offset in [('row_index',85),('row_history',91),('injury_type',150),('file_payload',406+target),('file_length',32),('archive_count',36),('notification',678),('queue_next',666),('queue_unread',670),('queue_counter',674),('message',687),('queue_tail',904),('allocation_calls',905),('allocation_bytes',909),('total',913),('start',917),('block_hash',921),('resolved',1255),('flag0',1029),('flag1',1030),('prepared_payload',1038)]:
   at=12+k*1259+offset;mutated=bytearray(raw);mutated[at]^=1;bad.write_bytes(mutated)
   p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,field,p.stdout,p.stderr);mutations[f'{scenario}_{name}_{field}']=True
 for pair in [1,81]:
  for profile in range(8):
   k=pair*32+profile*4
   for field,offset in [('prepared',678),('resolved',1255),('root_flag',1029),('parent_flag',1030),('prepared_payload',1038),('allocation',905),('total',913),('slot',687)]:
    mutated=bytearray(raw);mutated[12+k*1259+offset]^=1;bad.write_bytes(mutated)
    p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(pair,profile,field,p.stdout,p.stderr);mutations[f'profile_{pair}_{profile}_{field}']=True
 sources=['src/sim/records/notify_manager_message.odin','src/sim/records/club_notify_manager.odin','src/sim/records/club_manager_resolver.odin','src/sim/records/club_alternate.odin','tools/penalty_oracle/club_alternate_relocations.inc','tools/penalty_oracle/club_alternate_pairs.inc','tools/penalty_oracle/club_notify_manager_relocations.inc','tools/penalty_oracle/run_club_notify_manager.py','tools/penalty_oracle/run_club_alternate.py','research/functions/club-notify-manager-static.json','research/functions/club-alternate-static.json','src/sim/records/notify_queue_create.odin','src/sim/records/recovery_expiry_history.odin','src/sim/records/recovery_expiry_routed.odin','src/sim/records/notify_delivery.odin','src/sim/records/notify_gated_message.odin','src/sim/records/notify_message.odin','src/sim/records/notify_queue.odin','src/sim/records/notify_gate.odin','src/sim/records/club_notify.odin','src/sim/records/club_date_selector.odin','src/sim/records/recovery_expiry.odin','src/sim/records/injury_history.odin','src/sim/records/recovery_refresh.odin','tools/check_recovery_expiry_routed/main.odin','tools/penalty_oracle/recovery_expiry_routed.c','tools/penalty_oracle/injury_history_relocations.inc','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','research/functions/notify-message-static.json','research/functions/notify-queue-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json','tools/penalty_oracle/run_notify_queue.py','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/run_recovery_expiry_routed.py','tools/penalty_oracle/run_injury_history.py','tools/penalty_oracle/run_recovery_expiry.py','tools/choice_audit/recovery_cold.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/recovery-cold-static.json','research/functions/injury-history-static.json']
 report=dict(target_sha256=TARGET,cases=2624,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,native_io_counts=native[0],mutations_detected=mutations,real_original_parent_and_history=True,original_RET8=True,archive_before_queue_before_invalidation_observed=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,source_and_table_guards_preserved=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Successful bounded 48+4-byte file-list operations via six CRT adapters; allocator entry uses real malloc/copy/free with A5 fresh bytes, not original CRT internals.','Nonnull bounded records; count32, four clubs/two manager tokens (IDs15/16/17), parent and alternate resolution; direct-manager control creates new partition with0/100 old slots; 16 nonreaction types plus silent81 without notification.','I/O failure diagnostics, broader alias/graph combinations, allocator failure diagnostics, reactions77..81, full cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/recovery-expiry-routed-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected','audit']},indent=2))
 print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
