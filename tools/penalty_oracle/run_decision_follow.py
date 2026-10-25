"""Verify full-dispatcher follow helpers, repeatability and corruption detection."""
import json,mmap,struct,subprocess,sys,os
from run import ROOT,CC,ODIN,WINE,TARGET,digest,run
from prepare_decision_follow import prepare

def u(b,p):return struct.unpack_from('<I',b,p)[0]
def records(b):
 p=3344
 for k in range(422):
  result=p+32+1048576+768;em=result+56+768+892+17848+32
  yield k,result,em
  p=em+86806+u(b,result+28)*44
 assert p==len(b)
def main():
 prepare();exe=ROOT/'build/decision-follow-oracle.exe';checker=ROOT/'build/check-decision-follow'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Itools/penalty_oracle','-Ibuild','-DWITH_TACTIC_GATE','-DWITH_ACTION_SCORE','-DWITH_SCORE_MARGIN','-DWITH_DISTANCE_ADJUST','-x','c','build/decision_execution_follow_pipeline.inc','-Wl,--disable-dynamicbase','-o',str(exe)])
 run([ODIN,'build','build/check_decision_execution_follow_sources','-o:none','-extra-linker-flags:-Wl,-stack_size,0x4000000','-out:'+str(checker)])
 seed=sys.argv[1] if len(sys.argv)>1 else '0';os.environ['CM_FOLLOW_SEED']=seed
 win=lambda p:'Z:'+str(p).replace('/','\\')
 corpus=ROOT/'build/decision-follow-original.bin';repeat=ROOT/'build/decision-follow-repeat.bin'
 for p in (corpus,repeat):run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
 assert digest(corpus)==digest(repeat);repeat.unlink()
 cmd=[str(checker),str(corpus),str(ROOT/'build/random-table.bin'),'execute'];output=run(cmd)[0];assert 'mismatches=0'in output
 with corpus.open('rb')as f:
  b=mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ);cases=list(records(b));boundaries={}
  for k,r,e in cases:site=hex(u(b,e+3986));boundaries[site]=boundaries.get(site,0)+1
  apply=next((k,r,e)for k,r,e in cases if u(b,e+3986)==0x70ef76);k,r,e=apply
  # A private writable mmap makes each negative test one-byte corruption only.
  with (ROOT/'build/decision-follow-mutant.bin').open('wb')as out:out.write(b)
  b.close()
 mut=ROOT/'build/decision-follow-mutant.bin';detected=[]
 with mut.open('r+b')as f:
  b=mmap.mmap(f.fileno(),0)
  for label,at in {'boundary':e+3986,'player':r+56+768+892+0x31,'world':e+21270+0xf5c9,'PRNG':r+16,'draw-count':r+28}.items():
   b[at]^=1;b.flush();bad=subprocess.run([str(checker),str(mut),*cmd[2:]],capture_output=True,cwd=ROOT);b[at]^=1
   assert bad.returncode!=0,label;detected.append(label)
  b.close()
 mut.unlink()
 sources=[ROOT/'src/sim/geometry/decision_execution_follow.odin',ROOT/'tools/penalty_oracle/prepare_decision_follow.py',ROOT/'tools/penalty_oracle/run_decision_follow.py',ROOT/'build/check_decision_execution_follow_sources/main.odin']
 report={'target_sha256':TARGET,'seed_offset':int(seed),'checker_output':output,'boundaries':boundaries,'repeat_identical':True,'mutation_classes':detected,'corpus_sha256':digest(corpus),'oracle_sha256':digest(exe),'sources_sha256':{str(p.relative_to(ROOT)):digest(p)for p in sources},'limitations':['Synthetic raw initial states; not a full match proof.','Phase coverage requires a separate reached path.']}
 (ROOT/'research/experiments/decision-follow-dispatcher-result.json').write_text(json.dumps(report,indent=2)+'\n');print(output,boundaries,flush=True)
if __name__=='__main__':main()
