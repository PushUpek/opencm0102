#!/usr/bin/env python3
"""Build, self-test, then attach bounded decision-step debugger acquisition."""
import argparse,json,subprocess,sys
from datetime import datetime,timezone
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT,TARGET,WINE,CC,digest,run
POINTS=(0x7110bb,0x7111f9,0x711339,0x711118,0x90cfc0,0x7111ae,0x90d073)
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--self-test',action='store_true');p.add_argument('--label',default='decision-live-01');p.add_argument('--calls',type=int,default=100);a=p.parse_args();assert a.label.replace('-','').isalnum() and 1<=a.calls<=1000
    for f in ('game/cm0102.exe','build/runtime-game/cm0102.exe'):assert digest(ROOT/f)==TARGET
    source=(ROOT/'tools/penalty_oracle/decision_step.c').read_text().replace('#include "main.c"','#include "../tools/penalty_oracle/main.c"').replace('#include "pressure_relocations.inc"','#include "../tools/penalty_oracle/pressure_relocations.inc"')
    source=source.replace('int main(int argc,char **argv){','extern void decision_fixture_ready(void);\nint decision_fixture_main(int argc,char **argv){').replace(' for(int mode=0;mode<3;mode++){seedp=0x6bcbd0;',' decision_fixture_ready();\n for(int mode=0;mode<3;mode++){seedp=0x6bcbd0;')
    (ROOT/'build/decision_fixture.inc').write_text(source)
    exe=ROOT/'build/trace_decision.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-sign-compare','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase','-Wl,--no-insert-timestamp','tools/runtime_probe/trace_decision.c','-lpsapi','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda path:'Z:'+str(path).replace('/','\\')
    sources=['tools/runtime_probe/check_decision_capture.py','tools/runtime_probe/trace_decision.c','tools/runtime_probe/run_decision_trace.py','tools/runtime_probe/main.c','tools/penalty_oracle/decision_step.c','tools/penalty_oracle/main.c','tools/penalty_oracle/pressure_relocations.inc']
    hashes={s:digest(ROOT/s) for s in sources};test=ROOT/'research/experiments/decision-tracer-self-identity.json'
    if a.self_test:
        label='decision-tracer-self';trace=ROOT/'build'/f'{label}.jsonl'
        run(wine+[str(exe),'--self-test',win(trace)])
        subprocess.run([sys.executable,'tools/runtime_probe/check_decision_capture.py',label,'--self-test'],cwd=ROOT,check=True)
        test.write_text(json.dumps(dict(sources_sha256=hashes,exe_sha256=digest(exe),fixture_include_sha256=digest(ROOT/'build/decision_fixture.inc'),trace_sha256=digest(trace)),indent=2)+'\n');return
    tested=json.loads(test.read_text());assert tested['sources_sha256']==hashes and tested['exe_sha256']==digest(exe)
    probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]));assert isolated_paths(probe,'cm-analysis')
    prefix=ROOT/'build'/a.label;trace=prefix.with_suffix('.jsonl');arm=prefix.with_suffix('.arm');assert not trace.exists() and not arm.exists()
    reader=Reader(wine,probe['pid']);plan=[(f'point_{i}',address,1) for i,address in enumerate(POINTS)];before=reader.read(plan)
    assert [r['hex'] for r in before]==['8d','8a','66','8a','51','2d','8b'],before
    table_bytes=51000*4
    live_table=reader.read([(f'random-table-{offset}',0xaa2454+offset,min(4096,table_bytes-offset)) for offset in range(0,table_bytes,4096)])
    assert b''.join(bytes.fromhex(r['hex']) for r in live_table)==(ROOT/'build/random-table.bin').read_bytes()
    prefix.with_suffix('.identity.json').write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),probe=probe,target_sha256=TARGET,sources_sha256=hashes,exe_sha256=digest(exe),instruction_bytes_before=before,table_sha256=digest(ROOT/'build/random-table.bin'),calls_limit=a.calls),indent=2)+'\n')
    print(f'Attaching unarmed; arm after verifying ordinary match: {arm}',flush=True)
    subprocess.run(wine+[str(exe),'--attach-decision',str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),str(a.calls),'confirmed-isolated-copy'],check=True)
    after=reader.read(plan);assert before==after
    current=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]));assert current['pid']==probe['pid'] and isolated_paths(current,'cm-analysis')
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(probe=current,restored_instructions=after),indent=2)+'\n');print('Detached; seven instruction sites independently verified restored')
if __name__=='__main__':main()
