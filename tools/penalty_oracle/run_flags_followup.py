#!/usr/bin/env python3
"""Bounded translated argument cases and two queue loss/recovery waves."""
import json,re,struct,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def win(p):return 'Z:'+str(p).replace('/','\\')
def audit_relocations():
 listing=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','--insn-width=16','--start-address=0x670a30','--stop-address=0x67fd60',str(ROOT/'game/cm0102.exe')],text=True)
 expected=[]
 for line in listing.splitlines():
  m=re.match(r'\s*([0-9a-f]+):\s*((?:[0-9a-f]{2} )+)\s*(.*)',line)
  if not m:continue
  address=int(m[1],16);code=bytes.fromhex(m[2]);asm=m[3]
  if asm.startswith(('call','j')):continue
  for j in range(len(code)-3):
   value=int.from_bytes(code[j:j+4],'little')
   if 0x960000<=value<0xdeffff and re.search(r'0x0*'+format(value,'x')+r'\b',asm):expected.append((address+j,value))
 actual=[tuple(int(v,16)for v in pair)for pair in re.findall(r'\{(0x[0-9a-f]+),(0x[0-9a-f]+)\}',(ROOT/'tools/penalty_oracle/grammar_languages_relocations.inc').read_text())]
 assert actual==expected and len(actual)==1815
 return len(actual)

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET;relocations=audit_relocations()
 specs=[('localization_raw_names','localization-raw-names',144,1248),('queue_allocation_images_sequence','queue-allocation-images-sequence',128,18616)];results={}
 for name,stem,count,size in specs:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe']);run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}'])
  paths=[ROOT/f'build/{stem}-{suffix}.bin' for suffix in ['original','repeat']]
  extra=[ROOT/'game/Data/language.ldb']if name.startswith('localization_')else[]
  for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path),*[win(p)for p in extra]])
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+count*size
  command=[str(ROOT/f'build/check_{name}'),str(paths[0]),*[str(p)for p in extra]];out,_=run(command)
  if name.startswith('localization_'):tests=[(k,off)for k in [0,7,16,23,32,48,64,96,112,143]for off in [16,20,224,225,508,1247]]
  else:tests=[(k,16+step*775+off)for k,step in [(8,14),(16,14),(8,15),(16,15),(8,17),(16,23),(127,23)]for off in [0,214,218,223,227,231,235,239,243,247,251,255,259,263,267,455,519]]
  bad=ROOT/f'build/{stem}-mutated.bin';bad.write_bytes(raw)
  for k,off in tests:
   pos=12+k*size+off
   with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
   args=[command[0],str(bad),*[str(p)for p in extra],*([str(k)]if not extra else[])]
   result=subprocess.run(args,capture_output=True);assert result.returncode==3,(name,k,off,result.returncode,result.stdout,result.stderr)
   with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
  bad.unlink();paths[1].unlink();results[name]=dict(cases=count,steps=24 if not extra else None,mismatches=0,repeat_identical=True,mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(paths[0]));print(name,out,flush=True)
 regressions=[]
 for checker,stem,extra in [('localization_prepositions','localization-prepositions',[str(ROOT/'game/Data/language.ldb')]),('localization_english_multi','localization-english-multi',[]),('localization_translated_bodies','localization-translated-bodies',[str(ROOT/'game/Data/language.ldb')]),('queue_recovered_alias_sequence','queue-recovered-alias-sequence',[]),('queue_repeated_recovery_sequence','queue-repeated-recovery-sequence',[]),('localization_translated_multi','localization-translated-multi',[str(ROOT/'game/Data/language.ldb')]),('localization_french_reordered','localization-french-reordered',[str(ROOT/'game/Data/language.ldb')]),('queue_allocator_fill_sequence','queue-allocator-fill-sequence',[]),('queue_allocator_image_sequence','queue-allocator-image-sequence',[])]:
  run([ODIN,'build',f'tools/check_{checker}',f'-out:build/regression-{checker}']);out,_=run([str(ROOT/f'build/regression-{checker}'),str(ROOT/f'build/{stem}-original.bin'),*extra]);regressions.append(dict(checker=checker,output=out))
 for pkg in ['numeric','geometry','records']:run([ODIN,'check',f'src/sim/{pkg}','-no-entry-point'])
 sources=['tools/penalty_oracle/run_flags_followup.py','src/sim/records/localization_translated_multi.odin','src/sim/records/localization_prepositions.odin','src/sim/records/language_ldb.odin','src/sim/records/localization_3013_templates.odin','src/sim/records/parent_event_growing_queue.odin','tools/penalty_oracle/grammar_languages_relocations.inc','tools/penalty_oracle/grammar_english_relocations.inc','tools/penalty_oracle/localization_relocations.inc','tools/penalty_oracle/localization_lookup_relocations.inc','tools/penalty_oracle/queue_heap_late.c','tools/penalty_oracle/crt_heap.c']+[f'tools/penalty_oracle/{name}.c'for name,*_ in specs]+[f'tools/check_{name}/main.odin'for name,*_ in specs]
 report=dict(date='2026-10-24',target_sha256=TARGET,language_ldb_sha256=digest(ROOT/'game/Data/language.ldb'),verified_language_operands=relocations,results=results,regressions=regressions,sources_sha256={s:digest(ROOT/s)for s in sources},limitations=['French/Italian FF/FF bypasses grammar; only neutral100/100 and literal -1/255 byte encodings are modeled. Other metadata and entity resolver remain open.','Nonuniform allocator image supplied explicitly by caller; native bytes use seed+step*17+allocation_ordinal*23+37*offset+(offset>>8),8 seeds,128x24 steps. Windows allocation contents are not assumed.','Pools and arbitrary pointer aliases remain open.'])
 (ROOT/'research/experiments/flags-followup-result.json').write_text(json.dumps(report,indent=2)+'\n')
if __name__=='__main__':main()
