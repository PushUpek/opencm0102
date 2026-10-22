#!/usr/bin/env python3
"""Continuous original expiry/history through real file I/O CRT adapters."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_injury_history import audit as history_audit
from run_recovery_expiry import audit as expiry_audit

def audit():
 a={'history':history_audit(),'parent_bytes':expiry_audit()}
 d=json.loads((ROOT/'research/functions/recovery-cold-static.json').read_text());items={int(i['address'],16):i for i in d['functions']['0062e700']['items']};prune={0x62e713:0x62e77c,0x62e7d2:0x62e7fa};seen=set();todo=[0x62e700];calls={}
 while todo:
  address=todo.pop()
  if address in seen:continue
  seen.add(address);i=items[address];op=i['instruction'];fall=address+len(bytes.fromhex(i['bytes']))
  if op.startswith('RET'):continue
  if op.startswith('CALL'):calls[f'{address:08x}']=op.split()[-1]
  if address in prune:todo.append(prune[address]);continue
  if op.startswith('J'):
   todo.append(int(op.split()[-1],16))
   if op.startswith('JMP'):continue
  todo.append(fall)
 assert calls=={'0062e7bd':'0x0058e340'}
 a['composed_parent']=dict(conditional_instructions=len(seen),calls=calls,pruned_edges={f'{x:08x}':f'{y:08x}' for x,y in prune.items()},conditions=['Nonnull record','Flag=0 or club+39=null'])
 return a

def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/recovery_expiry_history.c','-o','build/recovery_expiry_history_oracle.exe'])
 paths=[ROOT/'build'/f'recovery-expiry-history-{s}.bin' for s in ['original','repeat']];temp=ROOT/'build/recovery-expiry-history-temp.dat';assert not temp.exists();win=lambda p:'Z:'+str(p).replace('/','\\');native=[]
 for p in paths:
  output,_=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/recovery_expiry_history_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),win(temp)]);native.append(output);assert not temp.exists()
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*614 and native[0]==native[1]
 run([ODIN,'build','tools/check_recovery_expiry_history','-o:none','-out:build/check_recovery_expiry_history']);checker=ROOT/'build/check_recovery_expiry_history';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(4096):
  b=raw[12+k*614:12+(k+1)*614];_,scenario,rid,limit,index,flag,club,lb,la,archives=struct.unpack_from('<10I',b);active=rid<limit and index!=0xffffffff;kind=b[102]
  assert archives==int(active and kind!=0x51)
  if active:assert struct.unpack_from('<I',b,71+14)[0]==0xffffffff and b[150]==255
  counts['scenario_'+str(scenario)]+=1;counts['archives']+=archives;counts['invalidations']+=active;counts['silent_type_51']+=active and kind==0x51;counts['id_exit']+=rid>=limit;counts['inactive_exit']+=rid<limit and index==0xffffffff
  name='archive' if archives else 'silent' if active else 'id_exit' if rid>=limit else 'inactive'
  selected.setdefault((scenario,name),k)
  if archives:
   target=struct.unpack_from('<i',b,71+24)[0]
   assert b[406+target:406+target+48]==b[102:150] # original pre-invalidation payload
 assert counts['archives']==2040 and counts['invalidations']==2048 and counts['silent_type_51']==8
 bad=ROOT/'build/recovery-expiry-history-mutated.bin';mutations={}
 for (scenario,name),k in selected.items():
  b=raw[12+k*614:12+(k+1)*614];target=struct.unpack_from('<i',b,71+24)[0] if name=='archive' else 0
  for field,offset in [('row_index',85),('row_history',91),('injury_type',150),('file_payload',406+target),('file_length',32),('archive_count',36)]:
   at=12+k*614+offset;mutated=bytearray(raw);mutated[at]^=1;bad.write_bytes(mutated)
   p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,field,p.stdout,p.stderr);mutations[f'{scenario}_{name}_{field}']=True
 sources=['src/sim/records/recovery_expiry_history.odin','src/sim/records/recovery_expiry.odin','src/sim/records/injury_history.odin','src/sim/records/recovery_refresh.odin','tools/check_recovery_expiry_history/main.odin','tools/penalty_oracle/recovery_expiry_history.c','tools/penalty_oracle/injury_history_relocations.inc','tools/penalty_oracle/run_recovery_expiry_history.py','tools/penalty_oracle/run_injury_history.py','tools/penalty_oracle/run_recovery_expiry.py','tools/choice_audit/recovery_cold.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/recovery-cold-static.json','research/functions/injury-history-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,native_io_counts=native[0],mutations_detected=mutations,real_original_parent_and_history=True,original_RET8=True,archived_payload_and_live_index_observed_before_invalidation=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,source_and_table_guards_preserved=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Successful bounded 48+4-byte file-list operations, six CRT entrypoints adapted to harness CRT.','Nonnull record, notifications disabled; negative IDs/unsafe reached indexes rejected.','I/O failure diagnostics, club notification, dates/counters/numeric tail/full cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/recovery-expiry-history-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected','audit']},indent=2))
 print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
