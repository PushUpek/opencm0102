#!/usr/bin/env python3
"""Original one-iteration correction before threshold/RNG; independent Odin."""
import json,struct,subprocess,shutil
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from prepare_action_loop_correction import prepare
N=49152;ROW=88
u=lambda b,o=0:struct.unpack_from('<I',b,o)[0]
def main():
 audit=prepare();exe=ROOT/'build/action_loop_correction_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_loop_correction.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-loop-correction-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print('acquired '+path.name,flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==16+N*ROW
 run([ODIN,'build','tools/check_action_loop_correction','-o:none','-out:build/check_action_loop_correction']);checker=ROOT/'build/check_action_loop_correction'
 output,_=run([str(checker),str(paths[0])]);print(output,flush=True)
 counts=Counter();commands=Counter();selected={}
 for k in range(N):
  at=16+k*ROW;b=raw[at:at+ROW];side=u(b,8);other=1-side;shape=u(b,12);own=u(b,16+side*4)&65535;cmd=u(b,16+other*4)&65535;adjust=u(b,40+side*4)==u(b,48) and u(b,40+other*4)!=0;changed=b[76+side*4:80+side*4]!=struct.pack('<i',struct.unpack('<b',b[32+side*4:33+side*4])[0]);factor=u(b,68+side*4)
  counts['side_'+str(side)]+=1;counts['shape_'+str(shape)]+=1;counts['other_adjusted']+=adjust;counts['own_adjusted']+=own==5;counts['severity_changed']+=changed;counts['negative_zero_results']+=factor==0x80000000;counts['positive_zero_results']+=factor==0;counts['quiet_NaN_floor']+=own==5 and u(b,52+side*4)==0x7fc12345;counts['ignored_NaN_other']+=not adjust and u(b,60+other*4)==0x7fc54321
  if adjust:commands[str(cmd)]+=1;selected.setdefault('other',at)
  if own==5:selected.setdefault('own',at)
  if changed:selected.setdefault('severity',at)
  if not adjust and own!=5:selected.setdefault('ignored',at)
  if factor==0x80000000:selected.setdefault('negative_zero',at)
  if k%3==0:
   results=[raw[at+i*ROW+68:at+i*ROW+84] for i in range(3)]
   if len(set(results))>1:counts['PC_sensitive_triplets']+=1
 assert all(str(i) in commands for i in range(1,48)) and all(counts['shape_'+str(i)]==6144 for i in range(8)) and counts['PC_sensitive_triplets'] and counts['negative_zero_results'] and counts['quiet_NaN_floor']
 a=selected['other'];s=selected['severity'];o=selected['own'];z=selected['negative_zero'];side=u(raw,a+8)
 tests=[('factor_current',a+68+side*4),('factor_other',a+68+(1-side)*4),('severity_current',s+76+u(raw,s+8)*4),('severity_other',s+76+(1-u(raw,s+8))*4),('own_factor',o+68+u(raw,o+8)*4),('negative_zero_sign',z+71+u(raw,z+8)*4),('capture_count',a+84),('precision',a+4),('invalid_side',a+8)]
 bad=ROOT/'build/action-loop-correction-mutated.bin';shutil.copyfile(paths[0],bad);mutations={}
 with bad.open('r+b') as f:
  for name,off in tests:
   mask=128 if name=='negative_zero_sign' else 2 if name=='invalid_side' else 1
   f.seek(off);f.write(bytes([raw[off]^mask]));f.flush();p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);f.seek(off);f.write(raw[off:off+1]);f.flush();assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['src/sim/numeric/action_loop_correction.odin','src/sim/numeric/action_injury_risk.odin','src/sim/numeric/shot_binary.odin','src/sim/geometry/action_loop_correction.odin','src/sim/geometry/choice_caller.odin','tools/check_action_loop_correction/main.odin','tools/penalty_oracle/action_loop_correction.c','tools/penalty_oracle/action_loop_correction_relocations.inc','tools/penalty_oracle/action_severity.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/prepare_action_loop_correction.py','tools/penalty_oracle/run_action_loop_correction.py','research/functions/action-event-selection-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,precision=[24,53,64],counts=dict(counts),other_commands=dict(commands),repeat_identical=True,real_original_ftol=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,full_arena_unchanged=True,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},audit_sha256=digest(ROOT/'research/experiments/action-loop-correction-audit.json'),limitations=audit['limitations']+['Reached finite inputs: signed zero or magnitude 2^-32..32768; reached own79 additionally accepts quiet NaN, selecting floor2.','First/second risk, RNG, registration, full loop return and live are not composed with this isolated fragment.'])
 (ROOT/'research/experiments/action-loop-correction-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','other_commands','mutations_detected']}),flush=True)
if __name__=='__main__':main()
