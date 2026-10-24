#!/usr/bin/env python3
"""Audit and execute original006F56C0, including command-1 and PC rounding."""
import json,re,struct,subprocess,hashlib
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS
from run_notify_reaction_club import read_va

def audit():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 pe=(ROOT/'game/cm0102.exe').read_bytes()
 text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x6f56c0','--stop-address=0x6f57da',str(ROOT/'game/cm0102.exe')],text=True)
 items=[];relocs=[]
 for line in text.splitlines():
  m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
  if not m:continue
  addr=int(m[1],16);raw=bytes.fromhex(m[2]);assert read_va(pe,addr,len(raw))==raw
  items.append(dict(address=f'{addr:08X}',bytes=raw.hex(),instruction=m[3]))
  for off in range(len(raw)-3):
   target=struct.unpack_from('<I',raw,off)[0]
   if 0x400000<=target<0x1000000 and ('0x'+format(target,'x')) in m[3] and off+4==len(raw):relocs.append((addr+off,target))
 assert sum(len(bytes.fromhex(i['bytes']))for i in items)==0x11a
 (ROOT/'tools/penalty_oracle/action_selection_effect_relocations.inc').write_text(''.join('{0x%x,0x%x},\n'%v for v in relocs))
 constants={f'{a:08X}':read_va(pe,a,n).hex()for a,n in [(0x96d78c,4),(0x96d788,4),(0x96b040,4),(0x96d690,4),(0x968a78,4),(0x96d784,4),(0x969084,4),(0x96d780,4),(0x96a790,8),(0x96a648,8),(0x96d778,8),(0x96d770,8),(0x96d768,8)]}
 report=dict(target_sha256=TARGET,entry='006F56C0',end_exclusive='006F57DA',bytes=282,instructions=len(items),items=items,relocations=relocs,constants=constants,command_classes=list(read_va(pe,0x6f57e8,28)),caller=read_va(pe,0x6c9889,0x22).hex(),RNG_calls=0,writes=['player+4D'],stack_cleanup=8)
 (ROOT/'research/functions/action-selection-effect-static.json').write_text(json.dumps(report,indent=2)+'\n')
 return report

def main():
 static=audit();run([CC,*FLAGS,'tools/penalty_oracle/action_selection_effect.c','-o','build/action_selection_effect_oracle.exe'])
 paths=[ROOT/f'build/action-selection-effect-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_selection_effect_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+49152*28
 run([ODIN,'build','tools/check_action_selection_effect','-out:build/check_action_selection_effect'])
 checker=ROOT/'build/check_action_selection_effect';output,_=run([str(checker),str(paths[0])]);print(output,flush=True)
 tests=[12+k*28+24 for k in range(0,49152,193)];bad=ROOT/'build/action-selection-effect-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  result=subprocess.run([str(checker),str(bad)],capture_output=True);assert result.returncode==3,(pos,result.stdout,result.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 commands=Counter();precision_sensitive=0
 for k in range(49152):commands[str(struct.unpack_from('<i',raw,12+k*28+20)[0])]+=1
 for k in range(0,49152,3):precision_sensitive+=len({struct.unpack_from('<I',raw,12+(k+j)*28+24)[0]for j in range(3)})>1
 sources=['src/sim/numeric/action_selection_effect.odin','tools/penalty_oracle/action_selection_effect.c','tools/penalty_oracle/action_selection_effect_relocations.inc','tools/penalty_oracle/run_action_selection_effect.py','tools/check_action_selection_effect/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/action_target_factor_support.inc','src/sim/numeric/shot_binary.odin','src/sim/numeric/action_injury_risk.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=49152,mismatches=0,repeat_identical=True,player_image_checked=True,CW_TOP_stack_checked=True,RNG_calls=0,precisions=[24,53,64],precision_sensitive_triplets=precision_sensitive,command_values=len(commands),special_minus_one_cases=commands['-1'],mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['Finite normal/zero numerical domain, absolute input <=32768; no NaN/infinity/subnormal exception semantics.','Isolated actual helper and full player image; not a full selector or live capture.'])
 (ROOT/'research/experiments/action-selection-effect-result.json').write_text(json.dumps(report,indent=2)+'\n');bad.unlink();paths[1].unlink();print(json.dumps({k:v for k,v in report.items()if k!='sources_sha256'},indent=2))
if __name__=='__main__':main()
