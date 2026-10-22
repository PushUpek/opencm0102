#!/usr/bin/env python3
"""Original flag-cleared manager policy; no policy/helper result stubs."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_club_notify import audit as base_audit

def audit():
 base=base_audit();d=json.loads((ROOT/'research/functions/club-notify-manager-static.json').read_text());assert d['target_sha256']==TARGET;relocs=set();counts={}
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
     offset=b.find(target.to_bytes(4,'little'))
     if offset>=0:relocs.add((int(i['address'],16)+offset,target))
 assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs))==(ROOT/'tools/penalty_oracle/club_notify_manager_relocations.inc').read_text()
 base['manager_helpers']=counts;base['additional_relocations']=len(relocs);base['reached_helpers']=['005FE040','0053B900','005409B0','0053B3D0','005FD480','005FD6B0'];base['excluded_entrypoints_fatal']=['diagnostics']
 return base

def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_notify_manager.c','-o','build/club_notify_manager_oracle.exe'])
 paths=[ROOT/'build'/f'club-notify-manager-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_notify_manager_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+8192*112
 run([ODIN,'build','tools/check_club_notify_manager','-o:none','-out:build/check_club_notify_manager']);checker=ROOT/'build/check_club_notify_manager';output,_=run([str(checker),str(paths[0])]);counts=Counter();selected={}
 for k in range(8192):
  b=raw[12+k*112:12+(k+1)*112];_,mode,kind,shape,result=struct.unpack_from('<5I',b);byte=struct.unpack_from('<I',b,68)[0]
  counts['result_'+str(result)]+=1;counts[f'shape_{shape}']+=1;counts[f'class_{kind}']+=1;counts[f'mode_{mode}']+=1
  selected.setdefault((shape,kind,mode),k)
  if shape==0:
   expected=bool(byte and (kind==0 or mode in [0,2]));assert result==expected
   if kind==1 and byte:counts['helper6_mode_'+str(mode)+'_nonzero']+=1
  else:assert result==0
  if shape==3 and kind==1:counts['different_manager_ignored_after_hop']+=1
 assert counts['result_1']==1530 and counts['result_0']==6662 and counts['different_manager_ignored_after_hop']==1024
 bad=ROOT/'build/club-notify-manager-mutated.bin';mutations={}
 for key,k in selected.items():
  mutated=bytearray(raw);mutated[12+k*112+16]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(key,p.stdout,p.stderr);mutations['_'.join(map(str,key))]=True
 run([ODIN,'build','tools/check_club_notify_parent','-o:none','-out:build/check_club_notify_parent']);regression,_=run([str(ROOT/'build/check_club_notify_parent'),str(ROOT/'build/club-notify-parent-original.bin')])
 sources=['src/sim/records/club_notify_manager.odin','src/sim/records/club_date_selector.odin','tools/check_club_notify_manager/main.odin','tools/penalty_oracle/club_notify_manager.c','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/club_notify_manager_relocations.inc','tools/penalty_oracle/run_club_notify_manager.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/club-notify-static.json','research/functions/club-notify-manager-static.json']
 report=dict(target_sha256=TARGET,cases=8192,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,previous_parent_regression=regression,original_policy_and_all_reached_helpers=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,club_manager_sources_and_table_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Actual expiry call arguments, nonnull allocated graph, max four nodes and token-to-table-row identity.','Native root has no manager; three-club matrix, two manager rows, globals count32/2350=8/235C=32.','005FD6B0 optional output pointer is null as in the parent; standalone output/reset behavior and null fallback diagnostics excluded.','00630EE0 notification effects and continuous expiry/history/full refresh/live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/club-notify-manager-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
