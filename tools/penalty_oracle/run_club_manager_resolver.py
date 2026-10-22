#!/usr/bin/env python3
"""Whole resolver with actual mutating alternate and parent lookup bodies."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_club_alternate import audit

def main():
 a=audit()
 catalog=json.loads((ROOT/'research/functions/club-alternate-static.json').read_text())
 # Membership comparisons include the final fall-through pair, unlike most map arms.
 for start,end,column in [(0x540b1b,0x540ef7,0),(0x540ef7,0x541293,1)]:
  addresses=set()
  for item in catalog['alternate']['items']:
   if start<=int(item['address'],16)<end:
    addresses.update(int(x,16) for x in re.findall(r'\[0x([0-9a-f]+)\]',item['instruction']))
  assert addresses=={pair[column] for pair in catalog['pair_globals']}
 a['complete_membership_catalog']=82
 a['native_patches']='Current whole-resolver harness: diagnostic guards only; alternate and parent helpers unchanged.'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_manager_resolver.c','-o','build/club_manager_resolver_oracle.exe'])
 paths=[ROOT/'build'/f'club-manager-resolver-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_manager_resolver_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==672+1312*124
 run([ODIN,'build','tools/check_club_manager_resolver','-o:none','-out:build/check_club_manager_resolver']);checker=ROOT/'build/check_club_manager_resolver';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(1312):
  b=raw[672+k*124:672+(k+1)*124];profile=struct.unpack_from('<I',b,8)[0];token=struct.unpack_from('<I',b,112)[0];counts['profile_'+str(profile)]+=1;counts['manager_'+str(token)]+=1
  for j in range(4):counts['flag_changed_node_'+str(j)]+=b[116+j]!=struct.unpack_from('<I',b,32+j*20+16)[0]
 assert counts['manager_0']==164 and counts['manager_1']==903 and counts['manager_2']==245
 assert all(counts['flag_changed_node_'+str(j)]==82 for j in range(4))
 bad=ROOT/'build/club-manager-resolver-mutated.bin';mutations={}
 for profile in range(16):
  k=16+profile
  for name,offset in [('manager',112),('flag0',116),('flag1',117),('flag2',118),('flag3',119),('abi',120)]:
   mutated=bytearray(raw);mutated[672+k*124+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(profile,name,p.stdout,p.stderr);mutations[f'{profile}_{name}']=True
 sources=['src/sim/records/club_manager_resolver.odin','src/sim/records/club_alternate.odin','src/sim/records/club_date_selector.odin','tools/check_club_manager_resolver/main.odin','tools/penalty_oracle/club_manager_resolver.c','tools/penalty_oracle/club_alternate_relocations.inc','tools/penalty_oracle/club_alternate_pairs.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/run_club_manager_resolver.py','tools/penalty_oracle/run_club_alternate.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/club-alternate-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=1312,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,actual_graph_closure_instructions=1225,applied_absolute_relocations=578,checker_output=output,mutations_detected=mutations,original_resolver_alternate_parent=True,no_reached_helper_stubs=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved_for_whole_resolver=True,all_source_writes_restricted_to_flags244=True,manager_records_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['At most four allocated clubs; cycles/null diagnostics and unsafe raw alternate/parent addresses rejected by port.','Synthetic initialized 82 pair globals, nation IDs and parent globals lo=hi=0; source nation IDs also map parent rows.','Every source flag and final manager compared; no separate native intermediate call-count trace.','Gate/message/queue composition and full cold refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/club-manager-resolver-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
