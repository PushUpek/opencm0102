#!/usr/bin/env python3
"""Whole original direct-root gate, including discarded flag-reader result."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_club_notify import audit as base_audit

def audit():
 a=base_audit();d=json.loads((ROOT/'research/functions/notify-gate-static.json').read_text());assert d['target_sha256']==TARGET;relocs=set();counts={}
 for start,block in d['functions'].items():
  assert not block['has_more'] and block['total']==len(block['items'])
  end=max(int(i['address'],16)+len(bytes.fromhex(i['bytes'])) for i in block['items'])
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert decoded=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(decoded)
  for i in block['items']:
   if i['instruction'].startswith(('CALL','J')):continue
   b=bytes.fromhex(i['bytes'])
   for token in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
    target=int(token,16)
    if 0x400000<=target<0xe00000:
     off=b.find(target.to_bytes(4,'little'))
     if off>=0:relocs.add((int(i['address'],16)+off,target))
 assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs))==(ROOT/'tools/penalty_oracle/notify_gate_relocations.inc').read_text()
 a['gate_instructions']=counts;a['additional_relocations']=len(relocs);a['reached_helpers']=['00600A50','0053B900','005409B0','0053CA90','005FD210'];a['excluded_entrypoints_fatal']=['0053B3D0','00540A50','005FD480','005FD6B0','diagnostics']
 return a

def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_gate.c','-o','build/notify_gate_oracle.exe'])
 paths=[ROOT/'build'/f'notify-gate-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_gate_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*52
 run([ODIN,'build','tools/check_notify_gate','-o:none','-out:build/check_notify_gate']);checker=ROOT/'build/check_notify_gate';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(4096):
  fields=struct.unpack_from('<13I',raw,12+k*52);result,flag=fields[11:];counts['scenario_'+str(k%8)]+=1;counts['admit_'+str(result)]+=1
  counts['admit_with_zero_read']+=bool(result and flag==0);counts['admit_with_nonzero_status']+=bool(result and (fields[5] or fields[6]));counts['admit_out_of_table_manager']+=bool(result and fields[4] in [17,0x7fffffff])
 assert counts['admit_1']==2048 and counts['admit_0']==2048 and counts['admit_with_zero_read']>0 and counts['admit_out_of_table_manager']==1024
 bad=ROOT/'build/notify-gate-mutated.bin';mutations={}
 for scenario in range(8):
  for name,off in [('decision',44),('flag_read',48)]:
   mutated=bytearray(raw);mutated[12+scenario*52+off]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,p.stdout,p.stderr);mutations[f'{scenario}_{name}']=True
 sources=['src/sim/records/notify_gate.odin','src/sim/records/club_date_selector.odin','tools/check_notify_gate/main.odin','tools/penalty_oracle/notify_gate.c','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/club-notify-static.json','research/functions/notify-gate-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,original_gate_policy_resolver_and_flag_reader=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,club_and_manager_table_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Direct-root resolution only; gate nested policy tuple is (club,1,1,null,0).','Native fixed globals count32/2350=8/235C=32 and one manager row; includes null club and manager IDs outside allocation.','Manager read is separately queried for present-manager fixtures; gate discards its original nested result.','Parent/alternate resolver 00540A50, null-manager fallback, diagnostics and gate-to-message/queue composition remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-gate-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
