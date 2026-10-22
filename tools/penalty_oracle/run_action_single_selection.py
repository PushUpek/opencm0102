#!/usr/bin/env python3
"""Original flagged selector -> outgoing event boundary, independent Odin replay."""
import json,re,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=49152;ROW=152

def audit():
 raw=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',raw,60)[0];n=struct.unpack_from('<H',raw,pe+6)[0];start=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
 def read(va,size):
  for i in range(n):
   vs,rva,rs,off=struct.unpack_from('<4I',raw,start+40*i+8)
   if rva<=va-0x400000<rva+max(vs,rs):return raw[off+va-0x400000-rva:off+va-0x400000-rva+size]
  raise AssertionError(hex(va))
 items=json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text())['function']['items'];checked=0
 for x in items:
  a=int(x['address'],16)
  if 0x6d011b<=a<=0x6d01f9 or 0x6d0846<=a<=0x6d084d:
   expected=bytes.fromhex(x['bytes']);assert read(a,len(expected))==expected;checked+=1
 assert checked>70 and read(0x968a78,4)==struct.pack('<f',10)
 assert read(0x6d0850,40)==struct.pack('<10I',0x6d0175,0x6d01c6,0x6d0190,0x6d01ab,0x6d01e1,0x6d0175,0x6d0190,0x6d01ab,0x6d01c6,0x6d01e1)
 assert read(0x6d0878,11)==bytes([0,0,0,1,1,1,2,2,3,3,4])
 relocs=(ROOT/'tools/penalty_oracle/choice_relocations.inc').read_text()+(ROOT/'tools/penalty_oracle/action_single_selection.c').read_text()
 pairs=re.findall(r'\{(0x[0-9a-fA-F]+),(0x[0-9a-fA-F]+)\}',relocs)
 for a,b in pairs:assert read(int(a,16),4)==struct.pack('<I',int(b,16))
 return dict(original_instructions_checked=checked,absolute_relocations_checked=len(pairs),constant_f32='41200000',direct_codes=[1,2,3,4,5],random_codes=[1,1,1,3,3,3,4,4,2,2,5])

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET;static=audit()
 exe=ROOT/'build/action_single_selection_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_single_selection.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-single-selection-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print('acquired '+path.name,flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==16+N*ROW
 table=ROOT/'build/random-table.bin';assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 run([ODIN,'build','tools/check_action_single_selection','-o:none','-out:build/check_action_single_selection']);checker=ROOT/'build/check_action_single_selection'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();selected={};choices=Counter();codes=Counter()
 for k in range(N):
  at=16+k*ROW;b=raw[at:at+ROW];pc,factor,kind=struct.unpack_from('<3I',b,4);threshold=struct.unpack_from('<i',b,44)[0];yes,code=struct.unpack_from('<2I',b,48);nr=struct.unpack_from('<I',b,68)[0]
  counts['RNG']+=nr;counts['selected']+=yes;counts['rejected']+=not yes;counts['direct']+=yes and nr==1;counts['random_choice']+=nr==2;counts['negative_severity_selected']+=yes and bool(b[56]&128);counts['index_wraps']+=struct.unpack_from('<I',b,24)[0]==50999
  counts['threshold_negative']+=threshold<0;counts['threshold_zero']+=threshold==0;counts['threshold_over_50000']+=threshold>50000
  if yes:codes[str(code)]+=1;selected.setdefault('selected',at)
  else:selected.setdefault('rejected',at)
  if yes and nr==1:selected.setdefault('direct',at)
  if nr==2:choices[str(struct.unpack_from('<i',b,72+40+12)[0])]+=1;selected.setdefault('random',at)
  if k%3==0:
   thresholds=[struct.unpack_from('<i',raw,at+i*ROW+44)[0] for i in range(3)]
   if len(set(thresholds))>1:counts['PC_sensitive_threshold_triplets']+=1
 assert len(codes)==5 and len(choices)==11 and counts['direct'] and counts['PC_sensitive_threshold_triplets']
 a=selected['selected'];d=selected['direct'];z=selected['rejected'];s=selected['random']
 tests=[('threshold',a+44),('selected',a+48),('rejected',z+48),('direct_code',d+52),('random_code',s+52),('severity',a+56),('severity_upper',a+58),('source',a+60),('other',a+64),('final_CRT',s+32),('final_index',s+36),('final_bias',s+40),('draw_count',s+68),('class',d+12),('input_severity',a+16)]
 tests += [(f'draw_{j}_{name}',s+72+j*40+off) for j in range(2) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_CRT',16),('before_index',20),('before_bias',24),('after_CRT',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-single-selection-mutated.bin';mutations={}
 for name,off in tests:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 changed=bytearray(raw);off=s+72;changed[off:off+40],changed[off+40:off+80]=raw[off+40:off+80],raw[off:off+40];bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3;mutations['RNG_order_swap']=True
 sources=['src/sim/numeric/action_event_threshold.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/decision_distance_cube.odin','src/sim/geometry/action_single_selection.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_action_single_selection/main.odin','tools/penalty_oracle/action_single_selection.c','tools/penalty_oracle/action_severity.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run.py','tools/penalty_oracle/run_action_single_selection.py','research/functions/action-event-selection-static.json']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,counts=dict(counts),selected_codes=dict(codes),random_choices=dict(choices),static_audit=static,precision=[24,53,64],repeat_identical=True,baseline_and_observed_results_identical=True,native_ESP_nonvolatile_CW_TOP_preserved=True,RNG_table_unchanged=True,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Isolated flagged first-player selector 006D011B, after first!=null, flag!=0 and field4D>=4000; prefix/risk input locals are fixture inputs.','Outgoing 006D0980 calls are recording boundaries. No registration or event effects are executed; original selector epilogues RET20 are used only to unwind the private frame.','No two-player flag-zero loop, caller epilogue, live or full continuous equivalence.','Finite factor: signed zero or normal magnitude <=2^58; round-nearest PC24/53/64.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/action-single-selection-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected','checker_output']}),flush=True)
if __name__=='__main__':main()
