#!/usr/bin/env python3
"""Entry-held full-choice acquisition; controlled original-code self-test first."""
import argparse,json,subprocess,time,sys
from pathlib import Path
from datetime import datetime,timezone
from run import ROOT,TARGET,WINE,CC,digest,run
from capture_match import isolated_paths
from capture_choice_input import capture_choice
from capture_session import Reader
SOURCES=['tools/runtime_probe/trace_choice.c','tools/runtime_probe/run_choice_capture.py','tools/runtime_probe/capture_choice_input.py','tools/runtime_probe/main.c','tools/runtime_probe/capture_session.py','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc']

def build():
    prefix=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0].replace('#include "main.c"','#include "../tools/penalty_oracle/main.c"')
    body=r'''
static volatile unsigned choice_measure;
extern void choice_fixture_ready(void);
int choice_fixture_main(int argc,char **argv){
 if(argc!=3)return 2;image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!arena)return 3;
 const uint32_t relocations[][2]={
#include "../tools/penalty_oracle/choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocations)/sizeof(*relocations);i++){if(get32(va(relocations[i][0]))!=relocations[i][1])die("fixture relocation");put32(va(relocations[i][0]),(uint32_t)va(relocations[i][1]));}
 choice_fixture_ready();
 typedef void *(__attribute__((thiscall)) *Fn)(void *,int,int,void *,void *,void *,void *,void *,int);Fn fn=(Fn)va(0x6c6a30);
 unsigned char *before=malloc(1048576),*after=malloc(1048576);if(!before||!after)return 4;unsigned short modes[]={0x7f,0x27f,0x37f};
 for(unsigned k=0;k<6;k++){
  fixture((unsigned[]){0,18,54,892,988,1036}[k]);memcpy(before,arena,1048576);unsigned char *source=(void*)get32(arena+0xf582);int x=(signed char)source[0x102],y=(signed char)source[0x103];uint32_t rng[]={0x91ea30+k, k%2?50999:17,17},expected_rng[3],actual_rng[3];uint32_t outputs[2]={0x7f80a5ff,0x7f80a5ff},scores[2]={0x12345678,0x12345678},selected[2];
  __asm__ volatile("fldcw %0"::"m"(modes[k%3]));
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,before,1048576);reset_rng(rng);choice_measure=pass;unsigned char *o=(void*)(outputs+pass);selected[pass]=(uint32_t)fn(arena,x,y,o,o+1,o+2,o+3,scores+pass,-1);
   if(!pass){state(expected_rng);memcpy(after,arena,1048576);}else state(actual_rng);
  }
  if(selected[0]!=selected[1] || outputs[0]!=outputs[1] || scores[0]!=scores[1] || memcmp(expected_rng,actual_rng,12) || memcmp(after,arena,1048576))return 5;
 }
 free(before);free(after);return 0;
}
'''
    (ROOT/'build/choice_fixture.inc').write_text(prefix+body)
    exe=ROOT/'build/trace_choice.exe'
    run([CC,'-Itools/penalty_oracle','-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wno-sign-compare','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase','-Wl,--no-insert-timestamp','tools/runtime_probe/trace_choice.c','-lpsapi','-o',str(exe)])
    return exe

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--self-test',action='store_true');p.add_argument('--label',default='choice-live-20261020');p.add_argument('--calls',type=int,default=1);a=p.parse_args();assert a.label.replace('-','').isalnum() and 1<=a.calls<=6
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=build();wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda x:'Z:'+str(x).replace('/','\\')
    hashes={s:digest(ROOT/s) for s in SOURCES};test=ROOT/'research/experiments/choice-live-tracer-self-test.json'
    label='choice-tracer-self' if a.self_test else a.label;prefix=ROOT/'build'/label;trace=prefix.with_suffix('.jsonl');arm=prefix.with_suffix('.arm')
    if a.self_test:
        for path in (ROOT/'build').glob(label+'.jsonl.*.entry.*'):path.unlink()
        trace.unlink(missing_ok=True)
        command=wine+[str(exe),'--self-test',win(trace)];calls=6;probe=None
    else:
        tested=json.loads(test.read_text());assert tested['sources_sha256']==hashes and tested['exe_sha256']==digest(exe)
        probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
        assert isolated_paths(probe,'cm-analysis');assert not trace.exists() and not arm.exists()
        original_points=[0x6c6a30,0x71129b,0x71130e,0x90cfc0]+[s+5 for s in (0x6c6ac1,0x6c6ae3,0x6c7293,0x6c7474,0x6c74b8,0x6c770c,0x6c7909,0x6c825d,0x6c82c2,0x6bceec,0x6bcef5,0x6fa116,0x90d06e)]+[0x6c6c7e,0x6c86f0,0x6c6ef0]
        reader=Reader(wine,probe['pid']);before=reader.read([(f'point-{i}',at,1) for i,at in enumerate(original_points)])
        command=wine+[str(exe),'--attach-choice',str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),str(a.calls),'confirmed-isolated-copy'];calls=a.calls
        prefix.with_suffix('.identity.json').write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),probe=probe,target_sha256=TARGET,sources_sha256=hashes,instruction_bytes_before=before),indent=2)+'\n')
    process=subprocess.Popen(command,cwd=ROOT)
    print('Tracing '+label+'; waiting for entry-held capture'+(' (arm only after verifying match screen)' if not a.self_test else ''),flush=True)
    captured=[]
    try:
        for k in range(calls):
            ready=Path(str(trace)+f'.{k}.entry.ready');start=time.monotonic()
            while not ready.exists():
                assert process.poll() is None,'Tracer ended before entry gate'
                assert time.monotonic()-start<600,'Entry timeout'
                time.sleep(.1)
            entry=json.loads(ready.read_text())
            if probe is None:
                rows=[json.loads(x) for x in trace.read_text().splitlines()];pid=rows[0]['pid']
            else:pid=probe['pid']
            print(f'Entry {k} held: reading raw dependencies',flush=True)
            bundle,table=capture_choice(wine,pid,entry)
            (ROOT/'build'/f'{label}-{k}.snapshot.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n')
            (ROOT/'build'/f'{label}-{k}.table.bin').write_bytes(table);captured.append(k)
            Path(str(trace)+f'.{k}.entry.ack').touch()
        assert process.wait(timeout=60)==0
    finally:
        if process.poll() is None:
            for k in range(calls):Path(str(trace)+f'.{k}.entry.ack').touch()
            if not a.self_test:Path(str(arm)+'.stop').touch()
            try:process.wait(timeout=15)
            except subprocess.TimeoutExpired:raise RuntimeError('Tracer cleanup is still pending; do not stop the game')
    rows=[json.loads(x) for x in trace.read_text().splitlines()];assert rows[-1]['error']==0 and rows[-1]['completed']==calls
    if not a.self_test:
        after=reader.read([(r['label'],r['address'],r['size']) for r in before]);assert before==after
        prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored_instructions=after),indent=2)+'\n')
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,calls=calls,self_test=a.self_test,sources_sha256=hashes,exe_sha256=digest(exe),trace_sha256=digest(trace),fixture_include_sha256=digest(ROOT/'build/choice_fixture.inc'))
    dest=test if a.self_test else ROOT/'research/experiments'/f'{label}-capture-result.json';dest.write_text(json.dumps(report,indent=2)+'\n');print('Captured full choice entries='+str(calls),flush=True)
    subprocess.run([sys.executable,'tools/runtime_probe/check_choice_capture.py',label],cwd=ROOT,check=True)
if __name__=='__main__':main()
