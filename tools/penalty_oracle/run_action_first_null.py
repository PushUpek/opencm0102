#!/usr/bin/env python3
"""Original first-null access-violation contract and real empty-return controls."""
import json,struct,subprocess,shutil
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=12288;ROW=691;BASE=3344
u=lambda b,o=0:struct.unpack_from('<I',b,o)[0]
def audit():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 raw=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',raw,60)[0];sh=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
 def read(a,n):
  for i in range(struct.unpack_from('<H',raw,pe+6)[0]):
   va,sz,off=struct.unpack_from('<III',raw,sh+i*40+12)
   if va<=a-0x400000 and a-0x400000+n<=va+sz:return raw[off+a-0x400000-va:off+a-0x400000-va+n]
  raise AssertionError(hex(a))
 expected={0x6cfeac:'8b74242c',0x6cfeb0:'85f6',0x6cfeb2:'0f8406010000',0x6cffbe:'8b5c2434',0x6cffc2:'85db',0x6cffc4:'0f8411010000',0x6d0039:'8b4e6d'}
 items={int(x['address'],16):x for x in json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text())['function']['items']}
 for a,b in expected.items():assert read(a,len(bytes.fromhex(b)))==bytes.fromhex(b) and items[a]['bytes']==b
 # ESI remains the zero first-player argument. Nonvolatile-preserving calls
 # do not establish a valid first-player pointer before the unconditional load.
 for a,x in items.items():
  if 0x6cffbe<=a<0x6d0039:assert not x['instruction'].split(',')[0].endswith(' ESI')
 return dict(target_sha256=TARGET,first_argument_load='006CFEAC',first_null_jump='006CFEB2->006CFFBE',second_absent_jump='006CFFC4->006D00DB',fault_instruction='006D0039',fault_bytes='8B4E6D',instruction='MOV ECX,dword ptr [ESI+0x6D]',actual_first_info2d_read='006D003C',expected_read_address='0000006D',flag_is_consulted_only_after_fault=True,limitations=['Null first/non-null second is an invalid entry of this original image, not a normal loop path.','No claim that a valid game caller reaches this invalid combination. Both-null controls return normally.'])
def main():
 static=audit();exe=ROOT/'build/action_first_null_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_first_null.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-first-null-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print('acquired '+path.name,flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 run([ODIN,'build','tools/check_action_first_null','-o:none','-out:build/check_action_first_null']);checker=ROOT/'build/check_action_first_null';table=ROOT/'build/random-table.bin';assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();flags=Counter();sites=Counter();selected={}
 for k in range(N):
  at=BASE+k*ROW;b=raw[at:at+ROW];present=u(b,8);fault=u(b,167);assert present==fault
  counts['original_faults']+=fault;counts['actual_empty_returns']+=not fault;counts['RNG']+=u(b,247);counts['record_updates']+=u(b,239);counts['active_classifications']+=u(b,235)
  if fault:
   flags[f'{u(b,12):08X}']+=1;assert u(b,171)==0x6d0039 and u(b,179)==0x6d and u(b,183)==0 and u(b,187)==0x20001000 and u(b,191)==0xffffffc0 and u(b,199)==7;selected.setdefault('fault',at)
  else:selected.setdefault('empty',at)
  if u(b,239):selected.setdefault('refresh',at)
  if u(b,235):selected.setdefault('active',at)
  for j in range(u(b,247)):sites[f'{u(b,251+j*40):08X}']+=1
 assert counts['original_faults']==counts['actual_empty_returns']==6144 and len(flags)==4 and counts['active_classifications'] and counts['record_updates']
 a=selected['fault'];e=selected['empty'];r=selected['refresh'];ac=selected['active']
 tests=[('fault_present',a+167),('fault_instruction',a+171),('read_operation',a+175),('null_read_address',a+179),('null_ESI',a+183),('second_EBX',a+187),('fault_stack_delta',a+191),('control_word',a+195),('fault_x87_depth',a+199),('empty_fault',e+167),('empty_capture',e+203),('first_severity',a+203),('second_severity',ac+207),('first_kind',a+211),('second_kind',ac+215),('first_factor',a+219),('second_factor',ac+223),('lookup_token',ac+227),('lookup_calls',a+231),('class_calls',ac+235),('date_copy',r+239),('elapsed',r+243),('draw_count',a+247),('final_CRT',a+60),('final_index',a+64),('final_bias',a+68),('refresh_row',r+103),('date_scratch',r+150)]
 tests += [(f'trace_{name}',a+251+off) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_CRT',16),('before_index',20),('before_bias',24),('after_CRT',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-first-null-mutated.bin';shutil.copyfile(paths[0],bad);mutations={}
 with bad.open('r+b') as f:
  for name,off in tests:
   f.seek(off);f.write(bytes([raw[off]^1]));f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);f.seek(off);f.write(raw[off:off+1]);f.flush();assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
  off=a+251;f.seek(off);f.write(raw[off+40:off+80]+raw[off:off+40]);f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3;mutations['RNG_order_swap']=True
 sources=set(json.loads((ROOT/'research/experiments/action-risk-loop-result.json').read_text())['sources_sha256']);sources.update(['tools/penalty_oracle/action_first_null.c','tools/penalty_oracle/run_action_first_null.py','tools/check_action_first_null/main.odin'])
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,precision=[24,53,64],counts=dict(counts),fault_flag_arguments=dict(flags),RNG_sites=dict(sites),static=static,repeat_identical=True,baseline_observed_prefault_arena_rng_locals_scratch_identical=True,VEH_catches_unmodified_original_AV=True,private_recovery_not_original_RET20=True,actual_empty_controls_RET20=True,ESP_nonvolatile_CW_TOP_SEH_restored_by_private_recovery=True,existing_composed_APIs_reject_invalid_first_null=True,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sorted(sources)},limitations=static['limitations']+['Reached partial states use inherited lookup/refresh domain. Fault leaves one x87 value, discarded only by private harness unwind.','No invented normal-return port for the faulting combination, no live-game reproduction or caller reachability proof.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/action-first-null-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected','checker_output','static']}),flush=True)
if __name__=='__main__':main()
