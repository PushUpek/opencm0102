#!/usr/bin/env python3
"""Original action through0070ED5F, signed bounds and nested RNG, no helper stubs."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=12288;ROW=832
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_random.c','-o','build/action_random_oracle.exe'])
 paths=[ROOT/f'build/action-random-{s}.bin'for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_random_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert len(raw)==12+N*ROW and raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_action_random','-out:build/check_action_random']);checker=ROOT/'build/check_action_random';table=ROOT/'build/random-table.bin';args=[str(checker),str(paths[0]),str(table)];output,_=run(args);print(output,flush=True)
 selected={};counts=Counter();bounds=[]
 for k in range(N):
  start=12+k*ROW;b=raw[start:start+ROW];normal=struct.unpack_from('<I',b,424)[0];n=struct.unpack_from('<I',b,820)[0];counts['accepted'if normal else'rejected']+=1
  if normal:selected.setdefault('accepted',start)
  for j in range(n):
   off=start+500+j*40;site,depth,bound,result=struct.unpack_from('<2I2i',raw,off);counts[f'{site:08x}']+=1;counts['negative_bounds']+=bound<0;counts['recursive_calls']+=depth>0;counts['zero_bounds']+=bound==0
   selected.setdefault(f'{site:08x}',off)
   if site==0x70ed55:bounds.append(bound)
 assert counts['recursive_calls']>0 and counts['negative_bounds']>0 and min(bounds)<-65535 and max(bounds)>65535
 tests=[(selected['accepted']+off)for off in [44,58,260,420,424,428,432,436,440,444+0x20,820]]
 for site in ['0070ecb8','0070ed3c','0070ed55','0090d06e']:tests.extend(selected[site]+off for off in range(0,40,4))
 bad=ROOT/'build/action-random-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True)
  assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/action_random.c','tools/penalty_oracle/run_action_random.py','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/check_action_random/main.odin','src/sim/geometry/action_random.odin','src/sim/geometry/action_prefix.odin','src/sim/geometry/action_side_adjust.odin','src/sim/random/stream.odin','src/sim/random/traced.odin']
 report=dict(target_sha256=TARGET,cases=N,mismatches=0,end_exclusive='0070ED5F',baseline_observed_identical=True,repeat_identical=True,counts=dict(counts),second_bound_range=[min(bounds),max(bounds)],mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Constructed original entry->0070ED5F; no006C87E0 or rest of action.','Exact known frame bytes, registers, RNG, players/counters compared; no arbitrary scratch-register or all x87 status equivalence.','Finite source4D and established side-adjust numeric domain.'])
 (ROOT/'research/experiments/action-random-result.json').write_text(json.dumps(report,indent=2)+'\n');print('cases',N,'mutations',len(tests),'nested',counts['recursive_calls'],flush=True)
if __name__=='__main__':main()
