#!/usr/bin/env python3
"""Verify effect collector on original instructions and clean child termination."""
import json,struct,subprocess,time,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,CC,WINE,TARGET,run,digest
ARGS=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
def win(p):return 'Z:'+str(p).replace('/','\\')
def wait_file(p,predicate=lambda p:p.exists(),timeout=40):
 start=time.monotonic()
 while not predicate(p):
  if time.monotonic()-start>timeout:raise RuntimeError('timed out '+str(p))
  time.sleep(.05)
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 ready=ROOT/'build/selection-effect-ready.flag';go=ROOT/'build/selection-effect-go.flag';stop=ROOT/'build/selection-effect-self-stop.flag';trace=ROOT/'build/trace-selection-effect-self.jsonl'
 source=(ROOT/'tools/penalty_oracle/action_selection_effect.c').read_text()
 source=source.replace('unsigned v=k/3;', 'unsigned v=(k*1973)%16384;')

 pause=f' reset_rng((uint32_t[]){{0x12345678,0,0}});FILE*ready=fopen("{win(ready).replace(chr(92),chr(92)*2)}","w");if(!ready)die("ready");fprintf(ready,"%lu %lu",GetCurrentProcessId(),(unsigned long)image);fclose(ready);while(GetFileAttributesA("{win(go).replace(chr(92),chr(92)*2)}")==INVALID_FILE_ATTRIBUTES)Sleep(100);\n'
 anchor='for(unsigned k=0;k<49152;k++){'
 assert source.count(anchor)==1
 source=source.replace(anchor,pause+anchor)
 (ROOT/'build/selection_effect_fixture.c').write_text(source)
 flags=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--disable-dynamicbase']
 run([CC,'-Itools/penalty_oracle',*flags,'-Wl,--image-base,0x10000000','build/selection_effect_fixture.c','-o','build/selection_effect_fixture.exe'])
 run([CC,*flags,'tools/runtime_probe/trace_selection_effect.c','-lpsapi','-o','build/trace_selection_effect.exe'])
 for p in [ready,go,stop,trace]:p.unlink(missing_ok=True)
 child=subprocess.Popen(ARGS+['build/selection_effect_fixture.exe',win(ROOT/'game/cm0102.exe'),win(ROOT/'build/selection-effect-fixture-output.bin')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True);tracer=None;pid=None
 try:
  wait_file(ready);pid,image=map(int,ready.read_text().split());tracer=subprocess.Popen(ARGS+['build/trace_selection_effect.exe',str(pid),'0',win(trace),win(stop),'--original-fixture',str(image)],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
  wait_file(trace,lambda p:p.exists()and'armed'in p.read_text());go.touch()
  out,err=tracer.communicate(timeout=50);assert tracer.returncode==0,(tracer.returncode,out,err)
  out,err=child.communicate(timeout=50);assert child.returncode==0,(child.returncode,out,err)
  end=json.loads(trace.read_text().splitlines()[-1]);assert end['restored']==3 and end['detached']and end['error']==0
  raw=Path(str(trace)+'.cases.bin');assert struct.unpack_from('<3I',raw.read_bytes())==(0x314c4553,32,944)
  run(['/opt/homebrew/bin/odin','build','tools/check_selection_effect_live','-out:build/check_selection_effect_live']);out=run([str(ROOT/'build/check_selection_effect_live'),str(raw)])
  sources=['tools/runtime_probe/run_selection_effect_self_test.py','tools/runtime_probe/trace_selection_effect.c','tools/runtime_probe/selection_effect_live_capture.inc','tools/penalty_oracle/action_selection_effect.c','tools/check_selection_effect_live/main.odin','tools/penalty_oracle/action_selection_effect_relocations.inc','src/sim/numeric/action_selection_effect.odin']
  report=dict(target_sha256=TARGET,cases=32,normal_child_exit=True,cleanup=end,checker_output=out,corpus_sha256=digest(raw),sources_sha256={p:digest(ROOT/p)for p in sources})
  (ROOT/'research/experiments/selection-effect-tracer-self-test.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
 finally:
  if tracer is not None and tracer.poll()is None:stop.touch();tracer.communicate(timeout=15)
  if child.poll()is None and pid:subprocess.run(ARGS+['taskkill','/PID',str(pid),'/F'],cwd=ROOT,capture_output=True)
if __name__=='__main__':main()
