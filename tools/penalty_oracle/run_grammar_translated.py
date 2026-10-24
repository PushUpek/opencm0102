#!/usr/bin/env python3
"""Bounded English grammar and nine-language headline validation."""
import json, subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def win(p): return 'Z:'+str(p).replace('/','\\')
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 results={}
 for name,stem,count,size,textoff in [('grammar_english','grammar-english',216,2140,92),('localization_translated','localization-translated',144,1108,84),('localization_plain','localization-plain',96,1100,76),('render3013_text','render3013-text',3360,1120,96)]:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
  run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}'])
  original=ROOT/f'build/{stem}-original.bin'; old=original.read_bytes()
  fresh=ROOT/f'build/{stem}-verified.bin'
  args=[win(ROOT/'game/Data/language.ldb')] if name=='localization_translated' else []
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(fresh),*args])
  raw=fresh.read_bytes();assert raw==old and len(raw)==12+count*size
  extra=[str(ROOT/'game/Data/language.ldb')] if name=='localization_translated' else []
  command=[str(ROOT/f'build/check_{name}'),str(fresh),*extra]
  out,_=run(command)
  tests=[(k,off) for k in [0,count//2,count-1] for off in [textoff,textoff+1,size-1]] if name in ['grammar_english','localization_translated'] else []
  for k,off in tests:
   pos=12+k*size+off
   changed=bytearray(raw);changed[pos]^=1;fresh.write_bytes(changed)
   p=subprocess.run(command,capture_output=True);assert p.returncode==3,(name,k,off,p.returncode)
  fresh.unlink()
  results[name]=dict(cases=count,mismatches=0,fresh_original_identical=True,mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(original))
  print(name,out,flush=True)
 for package in ['geometry','records']:run([ODIN,'check',f'src/sim/{package}','-no-entry-point'])
 sources=['tools/penalty_oracle/run_grammar_translated.py','src/sim/records/grammar_english.odin','src/sim/records/language_ldb.odin','tools/penalty_oracle/grammar_english.c','tools/penalty_oracle/grammar_english_relocations.inc','tools/penalty_oracle/localization_translated.c','tools/penalty_oracle/localization_lookup_relocations.inc','tools/penalty_oracle/localization_relocations.inc','tools/check_grammar_english/main.odin','tools/check_localization_translated/main.odin']
 report=dict(target_sha256=TARGET,language_ldb_sha256=digest(ROOT/'game/Data/language.ldb'),results=results,sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['English ASCII upper/article/possessive and default language only; not full multilingual grammar.','Nine resource language IDs 2..10; four single-name headlines only. Original lookup and formatting, host file/allocation adapters; no GUI equivalence.'])
 (ROOT/'research/experiments/grammar-translated-result.json').write_text(json.dumps(report,indent=2)+'\n')
if __name__=='__main__':main()
