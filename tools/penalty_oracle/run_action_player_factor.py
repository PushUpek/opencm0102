#!/usr/bin/env python3
"""Original complete player-factor helper versus bounded independent x87 port."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_player_factor.py'])
 exe=ROOT/'build/action_player_factor_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_player_factor.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-player-factor-{name}.bin' for name in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_action_player_factor','-o:none','-out:build/check_action_player_factor'])
 checker=ROOT/'build/check_action_player_factor';output,_=run([str(checker),str(paths[0])]);print(output)
 controls=set();results=set();fields=set()
 for k in range(73728):
  row=struct.unpack_from('<6I',raw,12+k*24);controls.add((row[1],row[3],row[4]));fields.add(row[2]);results.add(row[5])
 assert len(controls)==3*256*3 and len(fields)==32 and len(results)>1000
 bad=ROOT/'build/action-player-factor-mutated.bin';mutations={}
 for name,k in [('null_argument',0),('matching_argument',256),('different_argument',512),('PC24',123),('PC53',1000),('PC64',2200),('negative_byte',255),('negative_float',5*2304+127)]:
  changed=bytearray(raw);changed[12+k*24+20]^=1;bad.write_bytes(changed)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 sources=['src/sim/numeric/action_player_factor.odin','src/sim/numeric/shot_binary.odin','tools/check_action_player_factor/main.odin','tools/penalty_oracle/action_player_factor.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_player_factor.py','tools/choice_audit/action_player_factor.py','research/functions/action-player-factor-static.json']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=73728,mismatches=0,precision=[24,53,64],all_signed_bytes=True,argument_cases=['null','non-null equal','non-null different'],f32_patterns=32,distinct_results=len(results),repeat_identical=True,original_full_helper=True,original_ftol_and_RET4=True,native_player_unchanged=True,native_cw_top_preserved=True,RNG_events=0,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Finite field1A2 zero or magnitude 2^-32..32768; NaN/Inf/subnormal rejected by port.','EAX integer result only; arbitrary scratch registers/flags and full x87 status not exported.','Standalone helper; no complete parent action, integration, or live.'])
 (ROOT/'research/experiments/action-player-factor-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','checker_output')}))
if __name__=='__main__':main()
