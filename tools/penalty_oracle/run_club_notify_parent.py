#!/usr/bin/env python3
"""Original club policy/parent lookup, bounded manager-free ancestors."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_club_notify import audit

def main():
 a=audit();a['reached_helpers']=['005FE040','0053B900','005409B0','0053B3D0'];a['excluded_entrypoints_fatal']=['005FD480','005FD6B0','diagnostics']
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_notify_parent.c','-o','build/club_notify_parent_oracle.exe'])
 paths=[ROOT/'build'/f'club-notify-parent-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_notify_parent_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*96
 run([ODIN,'build','tools/check_club_notify_parent','-o:none','-out:build/check_club_notify_parent']);checker=ROOT/'build/check_club_notify_parent';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(4096):
  b=raw[12+k*96:12+(k+1)*96];length,step,result=struct.unpack_from('<3I',b,36)
  counts['length_'+str(length)]+=1;counts['step_'+str(step)]+=1;counts['notify_'+str(result)]+=1
  if not result:counts['derived_parent_hops']+=length-1
  selected.setdefault(length,k)
  for j in range(4):
   link=struct.unpack_from('<i',b,52+j*8)[0];token=struct.unpack_from('<I',b,80+j*4)[0];assert token==link+17
 assert counts['notify_1']==1536 and counts['notify_0']==2560 and all(counts['length_'+str(i)]==1024 for i in range(1,5))
 tests=[('policy_'+str(i),i,44) for i in range(8)]+[('length_'+str(length)+'_token_'+str(j),k,80+j*4) for length,k in selected.items() for j in range(4)]
 bad=ROOT/'build/club-notify-parent-mutated.bin';mutations={}
 for name,k,offset in tests:
  mutated=bytearray(raw);mutated[12+k*96+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['src/sim/records/club_notify_parent.odin','src/sim/records/club_notify.odin','src/sim/records/club_date_selector.odin','tools/check_club_notify_parent/main.odin','tools/penalty_oracle/club_notify_parent.c','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/run_club_notify_parent.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),separate_original_parent_pointer_queries=16384,audit=a,checker_output=output,mutations_detected=mutations,original_policy_and_lookup=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,club_array_and_manager_table_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Present root; expiry arguments (club,0,1,null,0); at most four clubs with manager-free ancestors.','Root manager cases as immediate policy; fixed native globals count32/2350=8/235C=32, one allocated manager row.','Parent-manager flag-cleared paths 005FD480/005FD6B0, notification effects 00630EE0, cycles/diagnostics remain unexecuted.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/club-notify-parent-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
