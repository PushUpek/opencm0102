#!/usr/bin/env python3
"""Acquire whole 0076E040, compare Odin, repeat and inject output corruptions."""
import json,struct,subprocess,sys
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
sys.path.insert(0,str(ROOT/'tools/choice_audit'))
from recovery_cold import audit

def main():
 result=audit();(ROOT/'research/experiments/recovery-cold-audit.json').write_text(json.dumps(result,indent=2)+'\n')
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_date_address.c','-o','build/club_date_address_oracle.exe'])
 paths=[ROOT/'build'/f'club-date-address-{suffix}.bin' for suffix in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_date_address_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_club_date_address','-o:none','-out:build/check_club_date_address'])
 checker=ROOT/'build/check_club_date_address';output,_=run([str(checker),str(paths[0])])
 mutations={};bad=ROOT/'build/club-date-address-mutated.bin'
 for name,k,off in [('result',0,16),('negative_selector',128,12),('record_id',256,8),('base',512,4),('sequence',0,0),('sign_boundary_result',127,16),('wrap_result',1024,16)]:
  mutated=bytearray(raw);mutated[12+k*20+off]^=1;bad.write_bytes(mutated)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 selectors=set();negative=wraps=0
 for k in range(65536):
  _,base,rid,selector,value=struct.unpack_from('<5I',raw,12+k*20)
  signed=struct.unpack('<b',bytes([selector&255]))[0];selectors.add(signed);negative+=signed<0
  unwrapped=base+rid*110+signed*20+58;wraps+=not 0<=unwrapped<=0xffffffff
  assert value==unwrapped&0xffffffff
 assert len(selectors)==256 and negative==32768 and wraps>0
 sources=['src/sim/records/club_date_address.odin','tools/check_club_date_address/main.odin','tools/penalty_oracle/club_date_address.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_club_date_address.py','tools/choice_audit/recovery_cold.py','research/functions/recovery-cold-static.json']
 report=dict(target_sha256=TARGET,cases=65536,mismatches=0,repeat_identical=True,selector_encodings=256,negative_selector_cases=negative,address_wrap_cases=wraps,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,input_memory_unchanged=True,original_helper_unmodified=True,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Address arithmetic only; returned synthetic address is never dereferenced.','No validation of table allocation, club selector policy, date contents, full cold refresh or live match.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/club-date-address-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps(report,indent=2))
if __name__=='__main__':main()
