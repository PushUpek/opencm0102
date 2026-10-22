#!/usr/bin/env python3
"""Whole 0062E700 in its no-history/no-notification domain, no callee stubs."""
import json,struct,subprocess,sys
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
sys.path.insert(0,str(ROOT/'tools/choice_audit'))
from recovery_cold import audit as cold_audit

def audit():
 cold_audit()
 d=json.loads((ROOT/'research/functions/recovery-cold-static.json').read_text())
 items={int(i['address'],16):i for i in d['functions']['0062e700']['items']}
 prune={0x62e713:0x62e77c,0x62e7af:0x62e7c2,0x62e7d2:0x62e7fa}
 seen=set();todo=[0x62e700]
 while todo:
  a=todo.pop()
  if a in seen:continue
  seen.add(a);i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
  if op.startswith('RET'):continue
  assert not op.startswith('CALL'),hex(a)
  if a in prune:todo.append(prune[a]);continue
  if op.startswith('J'):
   todo.append(int(op.split()[-1],16))
   if op.startswith('JMP'):continue
  todo.append(fall)
 return dict(all_instructions=len(items),conditional_reachable=len(seen),reached_calls=0,pruned_edges={f'{a:08x}':f'{b:08x}' for a,b in prune.items()},relocation={'0062E780':'00AE2364'},conditions=['Nonnull record.','Reached active injury type=0x51.','Flag=0 or source club+39=null.'])
def main():
 a=audit()
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/recovery_expiry.c','-o','build/recovery_expiry_oracle.exe'])
 paths=[ROOT/'build'/f'recovery-expiry-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/recovery_expiry_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+12288*186
 run([ODIN,'build','tools/check_recovery_expiry','-o:none','-out:build/check_recovery_expiry'])
 checker=ROOT/'build/check_recovery_expiry';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(12288):
  b=raw[12+k*186:12+(k+1)*186];_,rid,limit,index,flag,club,kind=struct.unpack_from('<7I',b)
  changed=b[28:59]!=b[59:90];injury_changed=b[90:138]!=b[138:186]
  counts['scenario_'+str(k//2048)]+=1;counts['invalid_id_exit']+=rid>=limit;counts['inactive_exit']+=rid<limit and index==0xffffffff
  counts['invalidations']+=changed;counts['injury_changes']+=injury_changed
  counts['flag_nonzero_club_null']+=bool(changed and flag and not club);counts['flag_zero_club_present']+=bool(changed and not flag and club)
  assert changed==injury_changed==(rid<limit and index!=0xffffffff)
 assert counts['invalidations']==8192 and counts['invalid_id_exit']==2048 and counts['inactive_exit']==2048
 bad=ROOT/'build/recovery-expiry-mutated.bin';mutations={}
 for scenario in range(6):
  for name,offset in [('row_index',73),('row_preserved',59),('injury_type',138),('injury_preserved',139)]:
   at=12+scenario*2048*186+offset;mutated=bytearray(raw);mutated[at]^=1;bad.write_bytes(mutated)
   p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,p.stdout,p.stderr);mutations[f'{scenario}_{name}']=True
 sources=['src/sim/records/recovery_expiry.odin','src/sim/records/recovery_refresh.odin','tools/check_recovery_expiry/main.odin','tools/penalty_oracle/recovery_expiry.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_recovery_expiry.py','tools/choice_audit/recovery_cold.py','research/functions/recovery-cold-static.json']
 report=dict(target_sha256=TARGET,cases=12288,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,original_parent_return=True,no_callee_stubs=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,table_guards_and_source_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Present record; negative IDs and invalid allocated injury indices rejected when reached.','Reached active type must be 0x51; flag must be zero or source club+39 null.','File-backed history, club notification, continuous partition-to-expiry and full cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/recovery-expiry-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps(report,indent=2))
if __name__=='__main__':main()
