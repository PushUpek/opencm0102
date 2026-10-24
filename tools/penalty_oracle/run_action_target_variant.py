#!/usr/bin/env python3
"""Original entry through kind16 admission, x87 stores and ordered RNG."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 listing=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','--insn-width=16','--start-address=0x6c87e0','--stop-address=0x6c8b3c',str(ROOT/'game/cm0102.exe')],text=True)
 expected=[]
 for line in listing.splitlines():
  m=re.match(r'\s*([0-9a-f]+):\s*((?:[0-9a-f]{2} )+)\s*(.*)',line)
  if not m:continue
  address=int(m[1],16);code=bytes.fromhex(m[2]);asm=m[3]
  if asm.startswith(('call','j')):continue
  for j in range(len(code)-3):
   value=int.from_bytes(code[j:j+4],'little')
   if 0x960000<=value<0xdeffff and re.search(r'0x0*'+format(value,'x')+r'\b',asm):expected.append((address+j,value))
 actual=[tuple(int(v,16)for v in m)for m in re.findall(r'\{(0x[0-9a-f]+),(0x[0-9a-f]+)\}',(ROOT/'tools/penalty_oracle/action_target_factor_relocations.inc').read_text())];assert actual==expected
 run([CC,*FLAGS,'tools/penalty_oracle/action_target_variant.c','-o','build/action_target_variant_oracle.exe'])
 paths=[ROOT/f'build/action-target-variant-{s}.bin'for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_variant_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert len(raw)==12+12288*1316 and raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_action_target_variant','-out:build/check_action_target_variant']);checker=ROOT/'build/check_action_target_variant';table=ROOT/'build/random-table.bin';out,_=run([str(checker),str(paths[0]),str(table)])
 counts=Counter();selected={}
 for k in range(12288):
  start=12+k*1316;b=raw[start:start+1316];counts['PC'+str(struct.unpack_from('<I',b,4)[0])]+=1;counts['phase'+str(struct.unpack_from('<b',b,902)[0])]+=1;counts['accepted']+=struct.unpack_from('<I',b,1300)[0];counts['clamped']+=struct.unpack_from('<I',b,944)[0]==0x3d4ccccd;counts['flags_calls']+=struct.unpack_from('<I',b,956)[0]
  if struct.unpack_from('<I',b,1300)[0]:counts['variant'+str(struct.unpack_from('<I',b,1308)[0])]+=1
  for j in range(struct.unpack_from('<I',b,1280)[0]):
   offset=start+960+j*40;site,depth,bound,result=struct.unpack_from('<2I2i',raw,offset);counts[f'{site:08x}']+=1;counts['negative']+=bound<0;counts['zero']+=bound==0;counts['refill']+=struct.unpack_from('<I',raw,offset+20)[0]==50999;selected.setdefault(site,offset)
 tests=[12+k*1316+off for k in [0,1,2,108,109,110,12287]for off in [932,944,948,952,956,1280,1284,1288,1292,1296,1300,1308,1312]]
 for off in selected.values():tests += [off+j for j in range(0,40,4)]
 bad=ROOT/'build/action-target-variant-mutated.bin';bad.write_bytes(raw)
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/run_action_target_variant.py','tools/penalty_oracle/action_target_variant.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/action_target_factor_relocations.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/check_action_target_variant/main.odin','src/sim/geometry/action_target_variant.odin','src/sim/geometry/action_target_admission.odin','src/sim/geometry/action_target_gate.odin','src/sim/geometry/action_target_factor.odin','src/sim/numeric/action_target_factor.odin','src/sim/geometry/distance.odin','src/sim/numeric/action_target_gate.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/action_injury_risk.odin','src/sim/random/stream.odin','src/sim/random/traced.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,cases=12288,mismatches=0,entry='006C87E0',accepted_boundary='006C8CCC',rejected_original_return=True,repeat_identical=True,baseline_observed_identical=True,relocation_operands_verified=len(expected),counts=dict(counts),mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Kind16, single eligible candidate, present source. Full original entry through factor, role selection, admission RNG and comparison.','Accepted branch uses explicit boundary unwind after action-choice RNG(4), before common corrections; no final target chosen. Rejected branch runs real iterator and returns NULL.','Not dispatcher integration or live proof.'])
 (ROOT/'research/experiments/action-target-variant-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
if __name__=='__main__':main()
