#!/usr/bin/env python3
"""Independent original post-energy fragment: all staff bytes and PC modes."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,run,digest

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 exe=ROOT/'build/action-post-energy-oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_post_energy.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-post-energy-{s}.bin'for s in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_action_post_energy','-out:build/check_action_post_energy'])
 checker=ROOT/'build/check_action_post_energy';output,_=run([str(checker),str(paths[0])]);print(output)
 bad=ROOT/'build/action-post-energy-mutated.bin';mutations=0
 for k in [0,6144,12287]:
  b=bytearray(raw);b[12+k*20+16]^=1;bad.write_bytes(b);p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3;mutations+=1
 sources=['src/sim/numeric/action_post_energy.odin','src/sim/numeric/action_loop_correction.odin','src/sim/numeric/action_injury_risk.odin','tools/check_action_post_energy/main.odin','tools/penalty_oracle/action_post_energy.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_post_energy.py']
 sources += [str(p.relative_to(ROOT)) for p in (ROOT/'src/sim/numeric').glob('*.odin')]
 report=dict(target_sha256=TARGET,cases=12288,mismatches=0,staff_bytes=256,field_patterns=16,precisions=[24,53,64],repeat_identical=True,native_ABI_CW_TOP_checked=True,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),oracle_sha256=digest(exe),sources_sha256={p:digest(ROOT/p)for p in sources},limits=['Original numeric fragment only; outgoing commentary is not executed.','Finite signed zero or absolute2^-16..5000; field patterns are a sample, not exhaustive f32 coverage.'])
 (ROOT/'research/experiments/action-post-energy-result.json').write_text(json.dumps(report,indent=2)+'\n')
 paths[1].unlink();bad.unlink()
if __name__=='__main__':main()
