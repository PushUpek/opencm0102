#!/usr/bin/env python3
"""Full419840 after queue loss: native recovery or bounded actual access fault."""
import json,struct,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS
SPECS=[('parent_event_native_recovery','parent-event-native-recovery',13107),('parent_event_native_fault','parent-event-native-fault',13119)]
def win(p):return 'Z:'+str(p).replace('/','\\')
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 results={}
 for name,stem,size in SPECS:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
  run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}'])
  paths=[ROOT/f'build/{stem}-{suffix}.bin'for suffix in ['original','repeat']]
  for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path),'edges'])
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==204012+960*size
  out,_=run([str(ROOT/f'build/check_{name}'),str(paths[0])])
  tests=[(k,off)for k in [0,3,191,959]for off in [488,680,3880,4516,4578,4584,4638,4690,4770,4818,4858,5080,5104,5172,5395,5523,5527,5531,5535,5539,5543,5547,5551,5555,5559,5751,12895,12899,12963,13027,13035,13039,13043,13065]]
  if name.endswith('fault'):tests += [(k,off)for k in [0,3,959]for off in [13107,13111,13115]]
  bad=ROOT/f'build/{stem}-mutated.bin';bad.write_bytes(raw)
  for k,off in tests:
   pos=204012+k*size+off
   with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
   p=subprocess.run([str(ROOT/f'build/check_{name}'),str(bad),str(k)],capture_output=True)
   assert p.returncode==3,(name,k,off,p.returncode,p.stdout,p.stderr)
   with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
  bad.unlink();paths[1].unlink()
  counts=dict(queue_writes=0,allocations=0,diagnostics=0)
  addresses=set()
  for k in range(960):
   b=raw[204012+k*size:204012+(k+1)*size];counts['queue_writes']+=sum(struct.unpack_from('<2I',b,5539));counts['allocations']+=struct.unpack_from('<I',b,12895)[0];counts['diagnostics']+=sum(struct.unpack_from('<2I',b,5547))
   if name.endswith('fault'):
    code,site,address=struct.unpack_from('<3I',b,13107);assert code==0xc0000005 and site==0x785f43 and address<65536;addresses.add(address)
  results[name]=dict(cases=960,mismatches=0,repeat_identical=True,mutations_detected=len(tests),corpus_sha256=digest(paths[0]),checker_output=out,counts=counts,fault_addresses=sorted(addresses))
  print(name,out,'mutations',len(tests),flush=True)
 regressions=[]
 for name,stem in [('parent_event_native_failure','parent-event-native-failure'),('parent_event_grown','parent-event-native-heap-base'),('parent_event_grown','parent-event-native-heap-edges'),('parent_queue_failure','parent-queue-failure'),('queue_after_loss','queue-after-loss'),('queue_loss_sequence','queue-loss-sequence'),('parent_event_followup','parent-event-followup')]:
  run([ODIN,'build',f'tools/check_{name}',f'-out:build/regression-{name}']);output,_=run([str(ROOT/f'build/regression-{name}'),str(ROOT/f'build/{stem}-original.bin')]);regressions.append(dict(checker=name,corpus=stem,output=output))
 run([ODIN,'check','src/sim/records','-no-entry-point'])
 files=set(['src/sim/records/parent_event_grown.odin','src/sim/records/parent_event_growing_queue.odin','tools/penalty_oracle/run_parent_event_native_recovery.py','tools/penalty_oracle/parent_event_native_failure.c','tools/penalty_oracle/main.c'])
 for name,*_ in SPECS:
  files.update([f'tools/penalty_oracle/{name}.c',f'tools/check_{name}/main.odin'])
 # All relocation includes and model dependencies are kept in the manifest.
 files.update(str(p.relative_to(ROOT))for p in (ROOT/'tools/penalty_oracle').glob('*.inc'))
 for folder in ['src/sim/records','src/sim/random','src/sim/numeric']:files.update(str(p.relative_to(ROOT))for p in (ROOT/folder).glob('*.odin'))
 report=dict(target_sha256=TARGET,bounded_results=results,total_cases=1920,mismatches=0,mutations_detected=sum(r['mutations_detected']for r in results.values()),regressions=regressions,sources_sha256={p:digest(ROOT/p)for p in sorted(files)},limitations=['Canonical separate auxiliary/name records, one parent invocation and two targeted routes; no arbitrary repeated parent or pointer aliases.','First route has up to8 recipients; allocation failure1..8, second route either8 fresh parties or first existing party. Recovery uses0/100/200/800/1600 initial slots; fault uses0/100 to keep read below64KiB.','Fresh OS memory seededA5; old lost allocation remains live and its full hash checked until explicit experiment cleanup.','Fault aborts the original caller; VEH transfers control to private experiment cleanup and restores its saved SEH/stack. It is not an original successful return.','Reads above64KiB may encounter mapped memory; no universal crash claim or emulation of those accesses.','No game process modifications, no whole-stage5 or full-match equivalence.'])
 (ROOT/'research/experiments/parent-event-native-recovery-result.json').write_text(json.dumps(report,indent=2)+'\n')
 print('cases=1920 mutations=',report['mutations_detected'],'regressions=',len(regressions),flush=True)
if __name__=='__main__':main()
