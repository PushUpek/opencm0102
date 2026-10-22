#!/usr/bin/env python3
"""Acquire the active-injury counter fragment, not expiry helper side effects."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def audit():
 d=json.loads((ROOT/'research/functions/recovery-refresh-static.json').read_text())
 assert digest(ROOT/'game/cm0102.exe')==TARGET==d['target_sha256']
 items=[i for i in d['refresh']['items'] if 0x62c83a<=int(i['address'],16)<0x62c8b6]
 out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x62c83a','--stop-address=0x62c8b6',str(ROOT/'game/cm0102.exe')],text=True)
 decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
 assert decoded=={i['address']:i['bytes'] for i in items}
 assert {i['address']:i['instruction'] for i in items if i['instruction'].startswith('CALL')}=={'0062c895':'CALL 0x0062e700','0062c8ac':'CALL 0x0062e700'}
 return dict(instructions=len(items),independent_decoder_matches=True,entry='0062C83A',exit='0062CB35',expiry_boundary='0062E700',zero_initialized_stack_counters=['10','14','18','1C'])
def main():
 a=audit()
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/recovery_partition.c','-o','build/recovery_partition_oracle.exe'])
 paths=[ROOT/'build'/f'recovery-partition-{suffix}.bin' for suffix in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/recovery_partition_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+65536*40
 run([ODIN,'build','tools/check_recovery_partition','-o:none','-out:build/check_recovery_partition'])
 checker=ROOT/'build/check_recovery_partition';output,_=run([str(checker),str(paths[0])])
 counts=Counter();selected={}
 for k in range(65536):
  _,elapsed,days,lo,hi,half,full,injured,penalty,expire=struct.unpack_from('<10i',raw,12+k*40)
  if days<lo:branch='before_lower'
  elif days<hi:branch='middle_split' if elapsed<lo+days else 'middle_all_half'
  else:branch='expiry_split' if elapsed>days-lo else 'expiry_all_full'
  counts[branch]+=1;selected.setdefault(branch,k)
  counts['negative_output']+=min(half,full,injured)<0
  counts['expiry_calls']+=expire;counts['lower_equal']+=days==lo;counts['upper_equal']+=days==hi
  assert penalty==0 and half+full+injured==elapsed
 assert all(counts[n] for n in ['before_lower','middle_split','middle_all_half','expiry_split','expiry_all_full','negative_output','lower_equal','upper_equal'])
 tests=[(name,k,off) for name,k in selected.items() for off in [20,24,28,32,36]]
 mutations={};bad=ROOT/'build/recovery-partition-mutated.bin'
 for name,k,off in tests:
  mutated=bytearray(raw);mutated[12+k*40+off]^=1;bad.write_bytes(mutated)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,off,p.stdout,p.stderr);mutations[f'{name}_{off}']=True
 sources=['src/sim/records/recovery_partition.odin','tools/check_recovery_partition/main.odin','tools/penalty_oracle/recovery_partition.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_recovery_partition.py','research/functions/recovery-refresh-static.json']
 report=dict(target_sha256=TARGET,cases=65536,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Isolated integer counter partition with precomputed day inputs in 0..4096, signed 16-bit thresholds and zero initial counters.','0062E700 is replaced by a call-boundary observer checking manager/record/flag; its side effects are NOT executed or ported.','No date arithmetic, numeric tail, whole-function ABI claim, full cold refresh or live validation.'])
 (ROOT/'research/experiments/recovery-partition-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps(report,indent=2))
if __name__=='__main__':main()
