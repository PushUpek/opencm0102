#!/usr/bin/env python3
"""Original-code debugger fixture: collect/replay and require normal child exit."""
import json,struct,subprocess,time
from pathlib import Path
from run import ROOT,CC,WINE,run,digest
WINE_ARGS=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
def win(p):return 'Z:'+str(p).replace('/','\\')
def wait_file(p,condition=lambda p:p.exists(),timeout=30):
 start=time.monotonic()
 while not condition(p):
  if time.monotonic()-start>timeout:raise RuntimeError('timed out waiting for '+str(p))
  time.sleep(.05)
def main():
 (ROOT/'build/action_live_fixture_main.inc').write_text((ROOT/'tools/penalty_oracle/main.c').read_text())
 source=(ROOT/'tools/penalty_oracle/action_random.c').read_text().replace('#include "main.c"','#include "action_live_fixture_main.inc"').replace('pass<2','pass<1')
 ready=ROOT/'build/action-live-fixture-ready.flag';go=ROOT/'build/action-live-fixture-go.flag'
 source=source.replace(' for(unsigned k=0;k<12288;k++){',f' FILE*ready=fopen("{win(ready).replace(chr(92),chr(92)*2)}","w");if(!ready)die("ready");fprintf(ready,"%lu %lu",GetCurrentProcessId(),(unsigned long)image);fclose(ready);while(GetFileAttributesA("{win(go).replace(chr(92),chr(92)*2)}")==INVALID_FILE_ATTRIBUTES)Sleep(100);\n for(unsigned k=0;k<12288;k++){{')
 (ROOT/'build/action_live_fixture.c').write_text(source)
 flags=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--disable-dynamicbase']
 run([CC,'-Ibuild','-Itools/penalty_oracle',*flags,'-Wl,--image-base,0x10000000','build/action_live_fixture.c','-o','build/action_live_fixture.exe'])
 run([CC,*flags,'tools/runtime_probe/trace_action_random_extended.c','-lpsapi','-o','build/trace_action_random_extended.exe'])
 ready.unlink(missing_ok=True);go.unlink(missing_ok=True)
 child=subprocess.Popen(WINE_ARGS+['build/action_live_fixture.exe',win(ROOT/'game/cm0102.exe'),win(ROOT/'build/action-live-fixture-output.bin')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
 tracer=None;pid=None
 try:
  wait_file(ready);pid,image=map(int,ready.read_text().split());trace=ROOT/'build/trace-action-random-original-self-extended.jsonl';trace.unlink(missing_ok=True);stop=ROOT/'build/trace-action-random-self-stop.flag';stop.unlink(missing_ok=True)
  tracer=subprocess.Popen(WINE_ARGS+['build/trace_action_random_extended.exe',str(pid),'0',win(trace),win(stop),'--original-fixture',str(image)],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
  wait_file(trace,lambda p:p.exists()and'armed'in p.read_text());go.touch()
  out,err=tracer.communicate(timeout=40);assert tracer.returncode==0,(tracer.returncode,out,err)
  out,err=child.communicate(timeout=40);assert child.returncode==0,(child.returncode,out,err)
  rows=[json.loads(l)for l in trace.read_text().splitlines()];assert rows[-1]['restored']==9 and rows[-1]['detached']and rows[-1]['error']==0
  raw=Path(str(trace)+'.cases.bin');assert struct.unpack_from('<3I',raw.read_bytes())==(0x33525041,64,832)
  run(['/opt/homebrew/bin/odin','build','tools/check_action_random_extended_live','-out:build/check_action_random_extended_live'])
  output=run([str(ROOT/'build/check_action_random_extended_live'),str(raw),str(trace)+'.table.bin'])
  report=dict(cases=64,normal_child_exit=True,cleanup=rows[-1],checker_output=output,trace_sha256=digest(trace),corpus_sha256=digest(raw),sources_sha256={p:digest(ROOT/p)for p in ['tools/runtime_probe/run_action_random_extended_self_test.py','tools/runtime_probe/trace_action_random_extended.c','tools/runtime_probe/action_live_capture.inc','tools/check_action_random_extended_live/main.odin','tools/penalty_oracle/action_random.c']})
  (ROOT/'research/experiments/action-random-extended-tracer-self-test.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
 finally:
  if child.poll()is None and pid:subprocess.run(WINE_ARGS+['taskkill','/PID',str(pid),'/F'],cwd=ROOT,capture_output=True)
  if tracer is not None and tracer.poll()is None:tracer.communicate(timeout=10)
if __name__=='__main__':main()
