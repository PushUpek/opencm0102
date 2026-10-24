#!/usr/bin/env python3
"""Original French metadata and single in-place queue alias resize."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 specs=[('grammar_french_metadata','grammar-french-metadata',384,2148,[8,12,100,101,2147]),('queue_alias_resize','queue-alias-resize',256,838,[255,469,478,482,486,490,494,498,502,506,510,514,518,710])]
 results={}
 for name,stem,count,size,offsets in specs:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe']);run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}'])
  paths=[ROOT/f'build/{stem}-{v}.bin'for v in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
  for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+count*size
  checker=ROOT/f'build/check_{name}';out,_=run([str(checker),str(paths[0])]);tests=[12+k*size+off for k in [0,1,count//2,count-1]for off in offsets];bad=ROOT/f'build/{stem}-mutated.bin';bad.write_bytes(raw)
  for pos in tests:
   with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
   p=subprocess.run([str(checker),str(bad)],capture_output=True);assert p.returncode==3,(name,pos,p.returncode,p.stdout,p.stderr)
   with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
  paths[1].unlink();bad.unlink();results[name]=dict(cases=count,mismatches=0,repeat_identical=True,mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(paths[0]));print(name,out,flush=True)
 regressions=[]
 for checker,stem in [('queue_message_alias','queue-message-alias'),('queue_allocation_images_sequence','queue-allocation-images-sequence'),('queue_recovered_alias_sequence','queue-recovered-alias-sequence'),('grammar_english','grammar-english')]:
  run([ODIN,'build',f'tools/check_{checker}',f'-out:build/regression-{checker}']);out,_=run([str(ROOT/f'build/regression-{checker}'),str(ROOT/f'build/{stem}-original.bin')]);regressions.append(dict(checker=checker,output=out))
 sources=['tools/penalty_oracle/run_selector_followup.py','src/sim/records/grammar_french_metadata.odin','src/sim/records/parent_event_growing_queue.odin','src/sim/records/grammar_english.odin','tools/penalty_oracle/queue_heap_late.c','tools/penalty_oracle/crt_heap.c','tools/penalty_oracle/grammar_languages_relocations.inc','tools/penalty_oracle/grammar_english_relocations.inc']+[f'tools/penalty_oracle/{name}.c'for name,*_ in specs]+[f'tools/check_{name}/main.odin'for name,*_ in specs]
 report=dict(date='2026-10-24',target_sha256=TARGET,results=results,regressions=regressions,sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['French article la/La, empty suffix, raw metadata0..5/default, ASCII names. No full entity resolver or GUI.','One successful explicitly guaranteed in-place resize with whole-slot message alias; original CRT HeapReAlloc executes and retained owner address is asserted. Preallocated OS block is larger than logical queue, so this tests address-stable resize, not moving growth. Moving/failing resize aliases and arbitrary overlaps remain open.'])
 (ROOT/'research/experiments/selector-followup-result.json').write_text(json.dumps(report,indent=2)+'\n')
if __name__=='__main__':main()
