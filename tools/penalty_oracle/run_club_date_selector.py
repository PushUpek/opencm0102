#!/usr/bin/env python3
"""Native predicate/selector/address composition, independent Odin and mutations."""
import json,struct,subprocess,sys
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
sys.path.insert(0,str(ROOT/'tools/choice_audit'))
from club_date_selector import audit

def main():
 result=audit();(ROOT/'research/experiments/club-date-selector-audit.json').write_text(json.dumps(result,indent=2)+'\n')
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_date_selector.c','-o','build/club_date_selector_oracle.exe'])
 paths=[ROOT/'build'/f'club-date-selector-{suffix}.bin' for suffix in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_date_selector_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+65536*36
 run([ODIN,'build','tools/check_club_date_selector','-o:none','-out:build/check_club_date_selector'])
 checker=ROOT/'build/check_club_date_selector';output,_=run([str(checker),str(paths[0])])
 counts=Counter();selected={}
 signed=lambda x:x if x<0x80000000 else x-0x100000000
 for k in range(65536):
  _,lo,hi,rid,flag,base,pred,sel,address=struct.unpack_from('<9I',raw,12+k*36)
  threshold=(hi-lo)&0xffffffff
  assert pred==int(signed(rid)>=signed(threshold))
  assert sel==(1 if flag else 2 if pred else 0)
  assert address==(base+rid*110+sel*20+58)&0xffffffff
  counts['selector_'+str(sel)]+=1;counts['predicate_'+str(pred)]+=1
  counts['subtraction_wrap']+=hi<lo;counts['signed_vs_unsigned_comparison']+=pred!=int(rid>=threshold)
  counts['flag_nonzero_low_byte_zero']+=bool(flag and flag&255==0)
  counts['threshold_equal']+=rid==threshold
  counts['address_wrap']+=base+rid*110+sel*20+58>0xffffffff
  for name,condition in [('equal',rid==threshold),('signed',pred!=int(rid>=threshold)),('low_byte_zero',flag and flag&255==0),('selector_zero',sel==0),('selector_two',sel==2),('wrap',hi<lo)]:
   if condition:selected.setdefault(name,k)
 assert all(counts['selector_'+str(i)] for i in range(3)) and all(counts[k] for k in ['subtraction_wrap','signed_vs_unsigned_comparison','flag_nonzero_low_byte_zero','threshold_equal','address_wrap'])
 tests=[('predicate_equal',selected['equal'],24),('predicate_signed',selected['signed'],24),('selector_low_byte_zero',selected['low_byte_zero'],28),('selector_zero',selected['selector_zero'],28),('selector_two',selected['selector_two'],28),('address',0,32),('wrapped_threshold',selected['wrap'],24),('sequence',0,0)]
 bad=ROOT/'build/club-date-selector-mutated.bin';mutations={}
 for name,k,offset in tests:
  mutated=bytearray(raw);mutated[12+k*36+offset]^=1;bad.write_bytes(mutated)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 # Recheck the preceding leaf after adding the selector to the shared package.
 run([ODIN,'build','tools/check_club_date_address','-o:none','-out:build/check_club_date_address'])
 regression,_=run([str(ROOT/'build/check_club_date_address'),str(ROOT/'build/club-date-address-original.bin')])
 sources=['src/sim/records/club_date_selector.odin','src/sim/records/club_date_address.odin','tools/check_club_date_selector/main.odin','tools/penalty_oracle/club_date_selector.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_club_date_selector.py','tools/choice_audit/club_date_selector.py','research/functions/club-date-selector-static.json','research/functions/recovery-cold-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(target_sha256=TARGET,cases=65536,mismatches=0,repeat_identical=True,counts=dict(counts),mutations_detected=mutations,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,input_memory_and_count_globals_unchanged=True,real_nested_predicate=True,real_selector_to_address=True,only_two_absolute_operands_relocated=True,checker_output=output,previous_leaf_regression=regression,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=result['limitations'])
 (ROOT/'research/experiments/club-date-selector-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps(report,indent=2))
if __name__=='__main__':main()
