#!/usr/bin/env python3
"""English3013 grammar+renderer and old partition reuse after recovery."""
import json,re,struct,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def win(p):return 'Z:'+str(p).replace('/','\\')
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 # Verify each retained English key against the exact original PE bytes.
 image=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',image,60)[0];sec=pe+24+struct.unpack_from('<H',image,pe+20)[0]
 templates=(ROOT/'src/sim/records/localization_3013_templates.odin').read_text();verified=0
 for a,quoted in re.findall(r'case (0x[0-9a-f]+):return (".*"),true',templates):
  va=int(a,16);text=json.loads(quoted).encode()
  for j in range(struct.unpack_from('<H',image,pe+6)[0]):
   vs,rv,rs,off=struct.unpack_from('<4I',image,sec+j*40+8)
   if rv<=va-0x400000<rv+max(vs,rs):
    at=off+va-0x400000-rv;assert image[at:at+len(text)+1]==text+b'\0';verified+=1;break
 assert verified==17
 specs=[('localization_english_multi','localization-english-multi',272,1236),('render3013_english_multi','render3013-english-multi',8192,1120),('queue_recovered_alias_sequence','queue-recovered-alias-sequence',128,9316)];results={}
 for name,stem,count,size in specs:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe']);run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}'])
  paths=[ROOT/f'build/{stem}-{suffix}.bin'for suffix in ['original','repeat']]
  for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()and len(raw)==12+count*size;command=[str(ROOT/f'build/check_{name}'),str(paths[0])];out,_=run(command)
  if name=='localization_english_multi':tests=[(k,off)for k in [0,72,88,104,135,208,224,271]for off in [12,16,212,213,400,1235]]
  elif name=='render3013_english_multi':tests=[(k,off)for k in [0,1,111,4096,8191]for off in [40,48,52,60,64,96,1119]]
  else:tests=[(k,16+step*775+off)for k,step in [(8,8),(16,8),(8,11),(0,11),(127,10),(24,9)]for off in [0,214,218,223,227,231,235,239,243,247,251,255,259,263,267,455,519]]
  bad=ROOT/f'build/{stem}-mutated.bin';bad.write_bytes(raw)
  for k,off in tests:
   pos=12+k*size+off
   with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
   p=subprocess.run([command[0],str(bad),*([str(k)]if name=='queue_recovered_alias_sequence'else[])],capture_output=True);assert p.returncode==3,(name,k,off,p.returncode,p.stdout,p.stderr)
   with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
  bad.unlink();paths[1].unlink();results[name]=dict(cases=count,mismatches=0,repeat_identical=True,mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(paths[0]));print(name,out,'mutations',len(tests),flush=True)
 regressions=[]
 for checker,stem,extra in [('grammar_english','grammar-english',[]),('localization_translated_bodies','localization-translated-bodies',[str(ROOT/'game/Data/language.ldb')]),('render3013_translated','render3013-translated',[str(ROOT/'game/Data/language.ldb')]),('queue_alias_sequence','queue-alias-sequence',[]),('action_target_none','action-target-none',[str(ROOT/'build/random-table.bin')])]:
  run([ODIN,'build',f'tools/check_{checker}',f'-out:build/regression-{checker}']);out,_=run([str(ROOT/f'build/regression-{checker}'),str(ROOT/f'build/{stem}-original.bin'),*extra]);regressions.append(dict(checker=checker,output=out))
 for pkg in ['numeric','geometry','records']:run([ODIN,'check',f'src/sim/{pkg}','-no-entry-point'])
 sources=['tools/penalty_oracle/run_target_factor_followup.py','src/sim/records/localization_3013_templates.odin','src/sim/records/localization_english_multi.odin','src/sim/records/render3013_english.odin','src/sim/records/grammar_english.odin','src/sim/records/render3013.odin','src/sim/records/parent_event_growing_queue.odin','tools/penalty_oracle/grammar_english_relocations.inc','tools/penalty_oracle/localization_relocations.inc','tools/penalty_oracle/render3013.c','tools/penalty_oracle/queue_heap_late.c','tools/penalty_oracle/crt_heap.c']+[f'tools/penalty_oracle/{name}.c'for name,*_ in specs]+[f'tools/check_{name}/main.odin'for name,*_ in specs]
 report=dict(date='2026-10-24',target_sha256=TARGET,verified_original_templates=verified,results=results,regressions=regressions,sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['All17 current English/default3013 templates, up to3 string arguments, grammar metadata100/100. Not full multilingual grammar or GUI.','Direct formatter compares1024 raw bytes, length and returned pointer offset. Continuous renderer compares visible string+NUL copied to anA5-filled GUI boundary buffer; stale formatter bytes afterNUL are not GUI text.','Renderer name resolver supplied Player/Club/Nation; same Club across identities does not prove first/second-club argument identity in a real career.','Recovered queue reuses retained old partition indices in anA5-initialized fresh allocation; does not generalize to arbitrary pointers or allocator contents. No full Odin pool model.'])
 (ROOT/'research/experiments/target-factor-followup-result.json').write_text(json.dumps(report,indent=2)+'\n')
if __name__=='__main__':main()
