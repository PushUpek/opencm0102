#!/usr/bin/env python3
"""Observe original severity instructions in a controlled child before live use."""
import json,subprocess,time,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,CC,WINE,TARGET,digest,run
ARGS=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
def win(p):return 'Z:'+str(p).replace('/','\\')
def wait_file(p,predicate=lambda p:p.exists(),timeout=40):
 start=time.monotonic()
 while not predicate(p):
  if time.monotonic()-start>timeout:raise RuntimeError('timeout '+str(p))
  time.sleep(.05)
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 ready=ROOT/'build/severity-ready.flag';go=ROOT/'build/severity-go.flag';stop=ROOT/'build/severity-self-stop.flag';trace=ROOT/'build/trace-severity-self.jsonl'
 source='''#define ACTION_SEVERITY_NO_MAIN
#include "action_severity.c"
int main(int argc,char**argv){if(argc!=2)return 1;image=map_image(argv[1]);const uint32_t rel[][2]={
#include "choice_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("fixture relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
entry=va(0x6cfe10);back=va(0x6cfeb2);full=0;*(uint8_t*)va(0x6cfeac)=0xe9;put32(va(0x6cfead),(uint32_t)boundary-(uint32_t)va(0x6cfeb1));
READY
for(unsigned k=0;k<128;k++){uint32_t before[]={0x8ab91234+k,k%2?50999:0,k*17};reset_rng(before);captures=0;execute();if(!abi_ok||captures!=1)die("fixture capture/ABI");}return 0;}
'''
 ready_win=win(ready).replace('\\','\\\\');go_win=win(go).replace('\\','\\\\')
 pause=f'FILE*f=fopen("{ready_win}","w");if(!f)die("ready");fprintf(f,"%lu %lu",GetCurrentProcessId(),(unsigned long)image);fclose(f);while(GetFileAttributesA("{go_win}")==INVALID_FILE_ATTRIBUTES)Sleep(100);'
 source=source.replace('READY',pause);(ROOT/'build/severity_fixture.c').write_text(source)
 flags=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--disable-dynamicbase']
 run([CC,'-Itools/penalty_oracle',*flags,'-Wl,--image-base,0x10000000','build/severity_fixture.c','-o','build/severity_fixture.exe'])
 run([CC,*flags,'tools/runtime_probe/trace_severity.c','-lpsapi','-o','build/trace_severity.exe'])
 for p in [ready,go,stop,trace]:p.unlink(missing_ok=True)
 child=subprocess.Popen(ARGS+['build/severity_fixture.exe',win(ROOT/'game/cm0102.exe')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True);tracer=None;pid=None
 try:
  wait_file(ready);pid,image=map(int,ready.read_text().split());tracer=subprocess.Popen(ARGS+['build/trace_severity.exe',str(pid),'0',win(trace),win(stop),'--original-fixture',str(image)],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
  wait_file(trace,lambda p:p.exists()and'armed'in p.read_text());go.touch()
  out,err=tracer.communicate(timeout=50);assert tracer.returncode==0,(tracer.returncode,out,err)
  out,err=child.communicate(timeout=50);assert child.returncode==0,(child.returncode,out,err)
  end=json.loads(trace.read_text().splitlines()[-1]);assert end['restored']==13 and end['detached']and end['error']==0
  run(['/opt/homebrew/bin/odin','build','tools/check_severity_live','-out:build/check_severity_live'])
  binary=Path(str(trace)+'.cases.bin');output,_=run([str(ROOT/'build/check_severity_live'),str(binary),str(trace)+'.table.bin'])
  sources=['tools/runtime_probe/run_severity_self_test.py','tools/runtime_probe/trace_severity.c','tools/runtime_probe/severity_live_capture.inc','tools/penalty_oracle/action_severity.c','tools/check_severity_live/main.odin','src/sim/geometry/action_severity.odin']
  report=dict(target_sha256=TARGET,cases=32,normal_child_exit=True,cleanup=end,checker_output=output,corpus_sha256=digest(binary),sources_sha256={p:digest(ROOT/p)for p in sources})
  (ROOT/'research/experiments/severity-tracer-self-test.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
 finally:
  if tracer is not None and tracer.poll()is None:stop.touch();tracer.communicate(timeout=15)
  if child.poll()is None and pid:subprocess.run(ARGS+['taskkill','/PID',str(pid),'/F'],cwd=ROOT,capture_output=True)
if __name__=='__main__':main()
