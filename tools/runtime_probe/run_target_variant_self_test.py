#!/usr/bin/env python3
"""Verify gate collector on original instructions and clean child termination."""
import json,struct,subprocess,time
from pathlib import Path
from run import ROOT,CC,WINE,run,digest
ARGS=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
def win(p):return 'Z:'+str(p).replace('/','\\')
def wait_file(p,predicate=lambda p:p.exists(),timeout=40):
 start=time.monotonic()
 while not predicate(p):
  if time.monotonic()-start>timeout:raise RuntimeError('timed out '+str(p))
  time.sleep(.05)
def main():
 ready=ROOT/'build/target-variant-ready.flag';go=ROOT/'build/target-variant-go.flag';stop=ROOT/'build/target-variant-self-stop.flag';trace=ROOT/'build/trace-target-variant-self.jsonl'
 source=(ROOT/'tools/penalty_oracle/action_target_variant.c').read_text()
 source=source.replace('put32(va(0x6c8dc7),(uint32_t)gate_rng-(uint32_t)va(0x6c8dcb));','').replace('pass<2','pass<1')
 source=source.replace('||draw_count!=1||draws[0].site!=0x6c8dc6','')
 pause=f' FILE*ready=fopen("{win(ready).replace(chr(92),chr(92)*2)}","w");if(!ready)die("ready");fprintf(ready,"%lu %lu",GetCurrentProcessId(),(unsigned long)image);fclose(ready);while(GetFileAttributesA("{win(go).replace(chr(92),chr(92)*2)}")==INVALID_FILE_ATTRIBUTES)Sleep(100);\n'
 source=source.replace(' for(unsigned k=0;k<12288;k++){',pause+' for(unsigned k=0;k<12288;k++){')
 (ROOT/'build/action_target_variant_fixture.c').write_text(source)
 flags=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--disable-dynamicbase']
 run([CC,'-Itools/penalty_oracle',*flags,'-Wl,--image-base,0x10000000','build/action_target_variant_fixture.c','-o','build/action_target_variant_fixture.exe'])
 run([CC,*flags,'tools/runtime_probe/trace_target_variant.c','-lpsapi','-o','build/trace_target_variant.exe'])
 for p in [ready,go,stop,trace]:p.unlink(missing_ok=True)
 child=subprocess.Popen(ARGS+['build/action_target_variant_fixture.exe',win(ROOT/'game/cm0102.exe'),win(ROOT/'build/target-variant-fixture-output.bin')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True);tracer=None;pid=None
 try:
  wait_file(ready);pid,image=map(int,ready.read_text().split());tracer=subprocess.Popen(ARGS+['build/trace_target_variant.exe',str(pid),'0',win(trace),win(stop),'--original-fixture',str(image)],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
  wait_file(trace,lambda p:p.exists()and'armed'in p.read_text());go.touch()
  out,err=tracer.communicate(timeout=50);assert tracer.returncode==0,(tracer.returncode,out,err)
  out,err=child.communicate(timeout=50);assert child.returncode==0,(child.returncode,out,err)
  end=json.loads(trace.read_text().splitlines()[-1]);assert end['restored']==7 and end['detached']and end['error']==0
  raw=Path(str(trace)+'.cases.bin');assert struct.unpack_from('<3I',raw.read_bytes())==(0x32565441,32,92)
  run(['/opt/homebrew/bin/odin','build','tools/check_target_variant_live','-out:build/check_target_variant_live']);out=run([str(ROOT/'build/check_target_variant_live'),str(raw),str(trace)+'.table.bin'])
  sources=['tools/runtime_probe/run_target_variant_self_test.py','tools/runtime_probe/trace_target_variant.c','tools/runtime_probe/target_variant_live_capture.inc','tools/penalty_oracle/action_target_variant.c','tools/check_target_variant_live/main.odin']
  report=dict(cases=32,normal_child_exit=True,cleanup=end,checker_output=out,corpus_sha256=digest(raw),sources_sha256={p:digest(ROOT/p)for p in sources})
  (ROOT/'research/experiments/target-variant-tracer-self-test.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
 finally:
  if tracer is not None and tracer.poll()is None:stop.touch();tracer.communicate(timeout=15)
  if child.poll()is None and pid:subprocess.run(ARGS+['taskkill','/PID',str(pid),'/F'],cwd=ROOT,capture_output=True)
if __name__=='__main__':main()
