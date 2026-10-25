#!/usr/bin/env python3
"""Verify coverage collection and explicit stop on an active original-code fixture."""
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
 active_stop='--stop-while-active'in sys.argv
 ready=ROOT/'build/direction-coverage-ready.flag';go=ROOT/'build/direction-coverage-go.flag';stop=ROOT/'build/direction-coverage-self-stop.flag';trace=ROOT/'build/trace-direction-coverage-self.jsonl'
 source=(ROOT/'tools/penalty_oracle/action_direction_complete.c').read_text()
 source=source.replace('pass<2','pass<1')
 source=source.replace('memcpy(snapshot,match,0x10000);','if(v%7==1){match[0x475a]=1;match[0x475c]=5;put32(match+0x4761,token1);source[0x27]=0;put32(match+0xf582,(uint32_t)match+0xc000);match[0xc027]=1;match[0x8ea8]=0;}memcpy(snapshot,match,0x10000);')
 source=source.replace('if(memcmp(normalized,snapshot,0x10000))','memcpy(normalized+0x475a,snapshot+0x475a,16);if(memcmp(normalized,snapshot,0x10000))')

 pause=f' reset((uint32_t[]){{0x12345678,0,0}});FILE*ready=fopen("{win(ready).replace(chr(92),chr(92)*2)}","w");if(!ready)die("ready");fprintf(ready,"%lu %lu",GetCurrentProcessId(),(unsigned long)image);fclose(ready);while(GetFileAttributesA("{win(go).replace(chr(92),chr(92)*2)}")==INVALID_FILE_ATTRIBUTES)Sleep(100);\n'
 anchor='for(unsigned k=0;k<98304;k++){'
 assert source.count(anchor)==1
 source=source.replace(anchor,pause+anchor)
 (ROOT/'build/direction_coverage_fixture.c').write_text(source)
 flags=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--disable-dynamicbase']
 run([CC,'-Itools/penalty_oracle',*flags,'-Wl,--image-base,0x10000000','build/direction_coverage_fixture.c','-o','build/direction_coverage_fixture.exe'])
 from prepare_direction_coverage import prepare
 _,sites=prepare()
 run([CC,*flags,'-Itools/runtime_probe','build/trace_direction_coverage.c','-lpsapi','-o','build/trace_direction_coverage.exe'])
 for p in [ready,go,stop,trace]:p.unlink(missing_ok=True)
 child=subprocess.Popen(ARGS+['build/direction_coverage_fixture.exe',win(ROOT/'game/cm0102.exe'),win(ROOT/'build/direction-coverage-fixture-output.bin')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True);tracer=None;pid=None
 try:
  wait_file(ready);pid,image=map(int,ready.read_text().split());tracer=subprocess.Popen(ARGS+['build/trace_direction_coverage.exe',str(pid),'0',win(trace),win(stop),'--original-fixture',str(image)],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
  wait_file(trace,lambda p:p.exists()and'armed'in p.read_text());go.touch()
  if active_stop:
   wait_file(trace,lambda p:'\"completed\":1}'in p.read_text());stop.touch()
  out,err=tracer.communicate(timeout=50);assert tracer.returncode==0,(tracer.returncode,out,err)
  out,err=child.communicate(timeout=50);assert child.returncode==0,(child.returncode,out,err)
  events=[json.loads(s)for s in trace.read_text().splitlines()];end=next(e for e in events if e['event']=='finished');coverage=events[-1];assert active_stop or(coverage['phase_resets']>0 and coverage['discipline_changes']>0);assert end['restored']==len(sites) and end['detached']and end['error']==0 and end['exceptions_seen']==0
  raw=Path(str(trace)+'.cases.bin');magic,captured_count,size=struct.unpack_from('<3I',raw.read_bytes());assert magic==0x314c4446 and 0<captured_count<=32 and size==133874
  run(['/opt/homebrew/bin/odin','build','tools/check_direction_complete_live','-o:speed','-out:build/check_direction_complete_live']);out=run([str(ROOT/'build/check_direction_complete_live'),str(raw),str(trace)+'.table.bin'])
  sources=['tools/runtime_probe/trace_first_risk.c','tools/runtime_probe/run_direction_coverage_self_test.py','tools/runtime_probe/prepare_direction_coverage.py','tools/runtime_probe/prepare_direction_collector.py','tools/runtime_probe/direction_complete_live_capture.inc','tools/runtime_probe/direction_complete_live_capture.inc','tools/penalty_oracle/action_direction_complete.c','tools/check_direction_complete_live/main.odin','tools/penalty_oracle/action_direction_complete_relocations.inc','src/sim/geometry/action_direction_complete.odin']
  report=dict(stop_while_active=active_stop,target_sha256=TARGET,cases=captured_count,normal_child_exit=True,cleanup=end,coverage=coverage,checker_output=out,corpus_sha256=digest(raw),sources_sha256={p:digest(ROOT/p)for p in sources})
  (ROOT/('research/experiments/direction-coverage-tracer-active-stop.json'if active_stop else'research/experiments/direction-coverage-tracer-self-test.json')).write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2),flush=True)
 finally:
  if tracer is not None and tracer.poll()is None:stop.touch();tracer.communicate(timeout=15)
  if child.poll()is None and pid:subprocess.run(ARGS+['taskkill','/PID',str(pid),'/F'],cwd=ROOT,capture_output=True)
if __name__=='__main__':main()
