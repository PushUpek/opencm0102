#!/usr/bin/env python3
"""Fresh original comparisons for translated bodies, repeated queue recipients and CRT recovery."""
import json,struct,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def win(p):return 'Z:'+str(p).replace('/','\\')
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 results={}
 specs=[('localization_translated_bodies','localization-translated-bodies',432,1108),('queue_alias_sequence','queue-alias-sequence',128,6216),('crt_region_recovery','crt-region-recovery',8,64)]
 for name,stem,count,size in specs:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
  paths=[ROOT/f'build/{stem}-{suffix}.bin'for suffix in ['original','repeat']]
  for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),*([win(ROOT/'game/Data/language.ldb')]if name=='localization_translated_bodies'else[])])
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+count*size
  result=dict(cases=count,repeat_identical=True,corpus_sha256=digest(paths[0]))
  if name=='crt_region_recovery':
   rows=list(struct.iter_unpack('<16I',raw[12:]));assert all(r[4]==32768 and r[5]+r[6]==32768 and r[7]>0 and r[12]==r[7] and r[13]>=r[12] and r[14]==128 and r[15]==128*r[2]for r in rows)
   result.update(validation='original native invariants, no Odin allocator equivalence',allocations=sum(r[4]for r in rows),preserved_bytes=sum(r[9]for r in rows),grow_shrink_pairs=sum(r[14]for r in rows),rows=rows)
  else:
   run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}']);command=[str(ROOT/f'build/check_{name}'),str(paths[0]),*([str(ROOT/'game/Data/language.ldb')]if name=='localization_translated_bodies'else[])];out,_=run(command)
   tests=[(k,off)for k in [0,4,47,48,215,431]for off in [16,84,85,1107]]if name=='localization_translated_bodies'else[(k,16+step*775+off)for k,step in [(0,2),(8,4),(16,6),(24,7),(120,6),(127,7)]for off in [0,214,223,227,231,235,239,243,247,251,255,259,263,455,519]]
   bad=ROOT/f'build/{stem}-mutation.bin';bad.write_bytes(raw)
   for k,off in tests:
    pos=12+k*size+off
    with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
    p=subprocess.run([command[0],str(bad),*command[2:],*([str(k)]if name=='queue_alias_sequence'else[])],capture_output=True)
    assert p.returncode==3,(name,k,off,p.returncode,p.stdout,p.stderr)
    with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
   bad.unlink();result.update(mismatches=0,mutations_detected=len(tests),checker_output=out)
  paths[1].unlink();results[name]=result;print(name,result,flush=True)
 regressions=[]
 for name,stem in [('grammar_english','grammar-english'),('localization_translated','localization-translated'),('localization_plain','localization-plain'),('render3013_text','render3013-text'),('queue_loss_sequence','queue-loss-sequence')]:
  run([ODIN,'build',f'tools/check_{name}',f'-out:build/regression-{name}'])
  out,_=run([str(ROOT/f'build/regression-{name}'),str(ROOT/f'build/{stem}-original.bin'),*([str(ROOT/'game/Data/language.ldb')]if name=='localization_translated'else[])]);regressions.append(dict(checker=name,output=out))
 for name in ['geometry','records']:run([ODIN,'check',f'src/sim/{name}','-no-entry-point'])
 sources=['tools/penalty_oracle/run_stage5_action_followup.py','src/sim/records/language_ldb.odin','src/sim/records/parent_event_growing_queue.odin','tools/penalty_oracle/crt_pool_stress.c','tools/penalty_oracle/queue_heap_late.c','tools/penalty_oracle/localization_relocations.inc','tools/penalty_oracle/localization_lookup_relocations.inc']+[f'tools/penalty_oracle/{name}.c'for name,*_ in specs]+[f'tools/check_{name}/main.odin'for name,*_ in specs if name!='crt_region_recovery']
 report=dict(date='2026-10-24',target_sha256=TARGET,language_ldb_sha256=digest(ROOT/'game/Data/language.ldb'),results=results,regressions=regressions,sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Six one-name resource templates; translated bodies and escaped newlines added. Multilingual grammar, multi-argument bodies and GUI remain open.','Repeated recipients before buffer loss; fresh recipient pair after loss. Arbitrary aliases into lost owners are excluded.','CRT recovery uses original allocator and invariant checks, not full Odin pool model.'])
 (ROOT/'research/experiments/stage5-action-followup-result.json').write_text(json.dumps(report,indent=2)+'\n')
if __name__=='__main__':main()
