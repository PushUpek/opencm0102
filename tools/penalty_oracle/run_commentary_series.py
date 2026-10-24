"""Rebuild, repeat original x86 runs and reject mutations of observed outputs."""
import json,struct,subprocess,re,sys
from pathlib import Path
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
from prepare_decision_cleanup import prepare as prepare_cleanup
from prepare_action_direction_rare import prepare as prepare_rare
ARGS=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
def win(p):return 'Z:'+str(p).replace('/','\\')
def u(b,p):return struct.unpack_from('<I',b,p)[0]
def rows(b,kind):
 if kind=='replay':
  p=16
  for _ in range(384):
   yield p,65860,u(b,p+36),p+65860
   p+=65860+u(b,p+36)*40
 elif kind=='run':
  p=16
  for _ in range(1536):
   n=u(b,p+96+65536+23256+5416);base=96+65536+23256+5420+n*24
   yield p,base,u(b,p+88),p+base
   p+=base+u(b,p+88)*40
 elif kind in ('continuous','cleanup'):
  p=3344;emsize=21270 if kind=='cleanup' else 21206
  for _ in range(422):
   result=p+32+1048576+768;em=result+56+768+892+17848+32;d=u(b,result+28)
   yield p,em,d,em+emsize
   p=em+emsize+d*44
 else:
  size=u(b,8)
  for p in range(12,len(b),size):yield p,size,0,0

def offsets(b,kind):
 out={}
 def add(label,at):out.setdefault(label,at)
 for p,size,n,trace in rows(b,kind):
  if kind in ('filter','weather'):
   for j in (52,56,60,64,124,137,138,151):add('output-'+str(j),p+j)
   if u(b,p+68):
    for j in range(0,40,4):add('RNG-'+str(j),p+152+j)
  elif kind=='replay':
   for j in range(0,12,4):add('state-'+str(j),p+24+j)
   for j in (0,1,2,5,6,7,10,131,132,133):add('snapshot-'+str(j),p+56+65536+134+j)
   if n:
    for j in range(0,40,4):add('RNG-'+str(j),trace+j)
  elif kind=='run':
   for j in (76,80,84,92):add('result-'+str(j),p+j)
   # Queue final bytes and dictionary marks are independently recomputed.
   for j in (0,1,2,3,4,8,12,16,20,100,0x2d68):add('queue-'+str(j),p+96+65536+11628+j)
   add('mark',p+96+65536+23256)
   if n:
    for j in range(0,40,4):add('RNG-'+str(j),trace+j)
   nc=u(b,p+96+65536+23256+5416)
   if nc:
    for j in range(0,24,4):add('entry-'+str(j),p+96+65536+23256+5420+j)
  elif kind in ('continuous','cleanup'):
   em=size;result=p+32+1048576+768
   for j in (0,16,20,24):add('legacy-'+str(j),result+j)
   for j in (0,4,16,17,18,20,24,11644):add('comment-'+str(j),em+4146+j)
   if n:
    for j in range(0,44,4):add('RNG-'+str(j),trace+j)
   if kind=='cleanup' and u(b,em+21206):
    for j in range(0,64,4):
     if 32<=j<48 and j>=32+4*u(b,em+21206+28):continue
     add('cleanup-'+str(j),em+21206+j)
  elif kind=='carrier':
   before=p+16;after=before+65536
   for j in range(65536):
    if b[before+j]!=b[after+j]:add('changed-'+hex(j),after+j)
   # Bound the mutation suite, retaining distinct state fields.
   if len(out)>64:break
  elif kind in ('apply','phase'):
   if kind=='phase':
    for j in range(16):add('phase-'+str(j),p+1896+j)
   else:
    for j in (60,64,68,72,73,74,75,76,80):add('result-'+str(j),p+j)
    for j in range(892):
     if b[p+96+j]!=b[p+988+j]:add('player-'+str(j),p+988+j)
    if u(b,p+84):
     for j in range(0,40,4):add('RNG-'+str(j),p+1912+j)
  elif kind=='rare':
   if u(b,p+92)==0x70ef39:
    for j in range(9):add('nine-argument-'+str(j),p+148+j*4)
    add('nine-boundary',p+92)
   if u(b,p+144):
    for j in range(0,40,4):add('RNG-'+str(j),p+1984+j)
 return out

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 prepare_rare();prepare_cleanup()
 specs=[
 ('commentary-filter','commentary_filters.c','commentary-filters','check_commentary_filters','filter',['0']),
 ('commentary-weather','commentary_filters.c','commentary-filters','check_commentary_filters','weather',['1']),
 ('commentary-replay','commentary_replay.c','commentary-replay','check_commentary_replay','replay',[]),
 ('commentary-run','commentary_run.c','commentary-run','check_commentary_run','run',[]),
 ('action-direction-rare','../../build/action_direction_rare.c','action-direction-rare','check_action_direction_rare','rare',[]),
 ('action-assign-carrier','action_assign_carrier.c','action-assign-carrier','check_action_assign_carrier','carrier',[]),
 ('action-direction-apply','action_direction_apply.c','action-direction-apply','check_action_direction_apply','apply',['0']),
 ('action-begin-phase','action_direction_apply.c','action-direction-apply','check_action_direction_apply','phase',['1']),
 ('decision-execution-commentary','decision_execution_commentary.c','decision-execution-commentary','check_decision_execution_commentary','continuous',[]),
 ('decision-execution-cleanup','decision_execution_cleanup.c','decision-execution-cleanup','check_decision_execution_cleanup','cleanup',[])]
 flags=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Itools/penalty_oracle','-Ibuild','-Wl,--disable-dynamicbase']
 reports=[]
 for name,source,exe,checker,kind,extra in specs:
  print('start',name,flush=True)
  report_path=ROOT/'research/experiments'/f'{name}-result.json'
  old=json.loads(report_path.read_text())if '--resume'in sys.argv and report_path.exists()else None
  if old is None:run([CC,*flags,'tools/penalty_oracle/'+source,'-o','build/'+exe+'-oracle.exe'])
  else:
   # Resume only existing identical artifacts, unchanged port and oracle sources.
   assert old['repeat_identical']
   assert old['corpus_sha256']==digest(ROOT/'build'/f'{name}-original.bin')
   for path,hash_ in old['sources_sha256'].items():
    if path.startswith('src/')or path=='tools/'+checker+'/main.odin' or path in ('tools/penalty_oracle/'+source,'tools/penalty_oracle/main.c','tools/penalty_oracle/action_direction_prefix.c','tools/penalty_oracle/commentary_replay.c'):
     assert digest(ROOT/path)==hash_,path
  package='build/'+checker+'_sources' if kind in ('continuous','cleanup') else 'tools/'+checker
  opt=['-o:none','-extra-linker-flags:-Wl,-stack_size,0x4000000']if kind in ('continuous','cleanup') else ['-o:speed']
  run([ODIN,'build',package,*opt,'-out:build/'+checker])
  corpus=ROOT/'build'/f'{name}-original.bin';repeat=ROOT/'build'/f'{name}-repeat.bin'
  for path in (()if old is not None else(corpus,repeat)):run(ARGS+['build/'+exe+'-oracle.exe',win(ROOT/'game/cm0102.exe'),win(path),*extra])
  if old is None:assert digest(corpus)==digest(repeat),name;repeat.unlink()
  cmd=[str(ROOT/'build'/checker),str(corpus)]+([]if kind=='carrier'else[str(ROOT/'build/random-table.bin')])+(['execute']if kind in ('continuous','cleanup')else[])
  result=run(cmd)[0];assert 'mismatches=0'in result
  b=bytearray(corpus.read_bytes());mut=ROOT/'build/commentary-series-mutant.bin';tested=[]
  for label,at in offsets(b,kind).items():
   b[at]^=1;mut.write_bytes(b);b[at]^=1
   bad=subprocess.run([cmd[0],str(mut),*cmd[2:]],cwd=ROOT,capture_output=True)
   assert bad.returncode!=0,(name,label,at)
   tested.append(label)
  mut.unlink(missing_ok=True)
  stats={k:int(v)for k,v in re.findall(r'(cases|RNG|replacements|calls|rollbacks|replays|actor_boundaries|previous_changes|action_prefix_calls|missing_record_rejections)=(\d+)',result)}
  sources=['tools/penalty_oracle/run_commentary_series.py','tools/'+checker+'/main.odin']
  sources+= [str(p.relative_to(ROOT))for p in (ROOT/'src/sim/geometry').glob('*.odin')]
  sources+= [str(p.relative_to(ROOT))for p in (ROOT/'src/sim/random').glob('*.odin')]
  sources+= [str(p.relative_to(ROOT))for p in (ROOT/'src/sim/numeric').glob('*.odin')]
  sources+= [str(p.relative_to(ROOT))for p in (ROOT/'tools/penalty_oracle').glob('*')if p.suffix in ('.py','.c','.inc')]
  report=dict(target_sha256=TARGET,scope=kind,**stats,mismatches=0,checker_output=result,repeat_identical=True,mutations_detected=len(tested),mutation_classes=tested,corpus_sha256=digest(corpus),table_sha256=digest(ROOT/'build/random-table.bin'),native_executable_sha256=old['native_executable_sha256']if old else digest(ROOT/'build'/f'{exe}-oracle.exe'),sources_sha256={p:digest(ROOT/p)for p in sources},resumed_identical_native_artifact=old is not None)
  if kind=='cleanup':report['cleanup_cases']=sum(u(b,e+21206)!=0 for _,e,_,_ in rows(b,kind));report['owned_list_free_events']=sum(u(b,e+21206+28)for _,e,_,_ in rows(b,kind))
  if kind=='rare':report['nine_argument_cases']=sum(u(b,p+92)==0x70ef39 for p,_,_,_ in rows(b,kind))
  path=ROOT/'research/experiments'/f'{name}-result.json';path.write_text(json.dumps(report,indent=2)+'\n');reports.append(path)
  print(name,result,'mutations',len(tested),flush=True)
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 summary=dict(target_sha256=TARGET,cases=0,RNG=0,mutations_detected=0,reports_sha256={str(p.relative_to(ROOT)):digest(p)for p in reports},limitations=['Commentary2153 remains bounded before actor/date helper717470.','Synthetic valid normalized input domains; no full match or complete caller equivalence.','Cleanup continues only actual action-return/source198-store paths; other paths remain explicit boundaries.'])
 for p in reports:
  r=json.loads(p.read_text())
  for key in ('cases','RNG','mutations_detected'):summary[key]+=r.get(key,0)
 (ROOT/'research/experiments/commentary-series-result.json').write_text(json.dumps(summary,indent=2)+'\n');print(json.dumps(summary),flush=True)
if __name__=='__main__':main()
