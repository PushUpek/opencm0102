#!/usr/bin/env python3
"""Entry-held full-choice acquisition; controlled original-code self-test first."""
import argparse,json,subprocess,time,sys
from pathlib import Path
from datetime import datetime,timezone
from run import ROOT,TARGET,WINE,CC,digest,run
from capture_match import isolated_paths
from capture_decision_full_input import capture_full
from capture_session import Reader
RNG_SITES=sorted(set([0x6c6ac1,0x6c6ae3,0x6c7293,0x6c7474,0x6c74b8,0x6c770c,0x6c7909,0x6c825d,0x6c82c2,0x6bceec,0x6bcef5,0x6fa116,0x90d06e,0x7111a9,0x71137e,0x711527,0x711574,0x7115c2,0x7115f5]+[int(s,16) for s in json.loads((ROOT/'research/experiments/shot-score-audit.json').read_text())['RNG_sites']]))
POINTS=[0x7110bb,0x7116a7,0x90cfc0,0x6c6c7e,0x6c6a30,0x71129b,0x71130e]+[site+5 for site in RNG_SITES]
SOURCES=['tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/run_decision_late_step.py','tools/penalty_oracle/decision_late_step.c','tools/runtime_probe/capture_decision_full_input.py','tools/runtime_probe/trace_decision_full.c','tools/runtime_probe/run_decision_full_capture.py','tools/runtime_probe/capture_choice_input.py','tools/runtime_probe/main.c','tools/runtime_probe/capture_session.py','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/pressure_relocations.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/decision_action_relocations.inc','tools/penalty_oracle/shot_selection_relocations.inc','tools/penalty_oracle/shot_base_relocations.inc','tools/penalty_oracle/shot_score_relocations.inc','research/experiments/shot-score-audit.json','tools/penalty_oracle/decision_distance_relocations.inc']

def build(margin=False,distance=False,late=False):
    distance=distance or late
    margin=margin or distance
    shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0].replace('#include "main.c"','#include "../tools/penalty_oracle/main.c"')
    shared=shared.replace('static Patch patches[128];','static Patch patches[192];').replace('if(patch_count>128)','if(patch_count>192)')
    (ROOT/'build/decision_full_shared.h').write_text(shared)
    if late:
        subprocess.run([sys.executable,'-c',"from run_decision_late_step import prepare;prepare()"],cwd=ROOT/'tools/penalty_oracle',check=True)
    fixture=(ROOT/('build/decision_late_pipeline.inc' if late else 'tools/penalty_oracle/decision_choice.c')).read_text().replace('#include "decision_choice_shared.h"','#include "decision_full_shared.h"')
    if late:fixture=fixture.replace('for(unsigned pass=0;pass<3;pass++){','for(unsigned pass=0;pass<2;pass++){')
    fixture=fixture.replace('int main(int argc,char **argv){','static volatile unsigned decision_full_measure;\nextern void decision_full_fixture_ready(void);\nint decision_full_fixture_main(int argc,char **argv){')
    fixture=fixture.replace(' for(unsigned k=0;k<'+('576' if late else '432')+';k++){',' decision_full_fixture_ready();\n for(unsigned step=0;step<6;step++){unsigned k=(unsigned[]){'+('15,86,433,437,480,489' if late else '0,9,13,86,112,431')+'}[step];')
    fixture=fixture.replace('hooks(pass);','hooks(0);decision_full_measure=pass;')
    (ROOT/'build/decision_full_fixture.inc').write_text(fixture)
    (ROOT/'build/decision_full_rng.inc').write_text(','.join(hex(s) for s in sorted(RNG_SITES+([0x711714] if margin else [])+([0x7117bf,0x711896,0x7118af] if distance else [])+([0x711921,0x7119b5,0x7119be] if late else [])))+'\n')
    exe=ROOT/('build/trace_decision_late.exe' if late else 'build/trace_decision_distance.exe' if distance else 'build/trace_decision_margin.exe' if margin else 'build/trace_decision_full.exe')
    run([CC,'-Itools/penalty_oracle','-Ibuild','-DWITH_TACTIC_GATE','-DWITH_ACTION_SCORE',*(['-DWITH_SCORE_MARGIN'] if margin else []),*(['-DWITH_DISTANCE_ADJUST'] if distance else []),*(['-DWITH_LATE_GATE'] if late else []),'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wno-sign-compare','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase','-Wl,--no-insert-timestamp','tools/runtime_probe/trace_decision_full.c','-lpsapi','-o',str(exe)])
    return exe

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--self-test',action='store_true');p.add_argument('--score-margin',action='store_true');p.add_argument('--require-margin',action='store_true');p.add_argument('--distance-adjust',action='store_true');p.add_argument('--late-gate',action='store_true');p.add_argument('--require-late',action='store_true');p.add_argument('--label',default='decision-full-live-20261020');p.add_argument('--calls',type=int,default=1);a=p.parse_args();a.distance_adjust=a.distance_adjust or a.late_gate;a.score_margin=a.score_margin or a.distance_adjust;assert a.label.replace('-','').isalnum() and 1<=a.calls<=32
    assert not a.require_late or (a.late_gate and not a.self_test and not a.require_margin)
    assert not a.require_margin or (a.score_margin and not a.self_test)
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=build(a.score_margin,a.distance_adjust,a.late_gate);wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda x:'Z:'+str(x).replace('/','\\')
    hashes={s:digest(ROOT/s) for s in SOURCES};test=ROOT/('research/experiments/decision-late-tracer-self-test.json' if a.late_gate else 'research/experiments/decision-distance-tracer-self-test.json' if a.distance_adjust else 'research/experiments/decision-margin-tracer-self-test.json' if a.score_margin else 'research/experiments/decision-full-tracer-self-test.json')
    label=('decision-late-tracer-self' if a.late_gate else 'decision-distance-tracer-self' if a.distance_adjust else 'decision-margin-tracer-self' if a.score_margin else 'decision-full-tracer-self') if a.self_test else a.label;prefix=ROOT/'build'/label;trace=prefix.with_suffix('.jsonl');arm=prefix.with_suffix('.arm')
    if a.self_test:
        for path in (ROOT/'build').glob(label+'.jsonl.*.entry.*'):path.unlink()
        trace.unlink(missing_ok=True)
        command=wine+[str(exe),'--self-test',win(trace)];calls=6;probe=None
    else:
        tested=json.loads(test.read_text());assert tested['sources_sha256']==hashes and tested['exe_sha256']==digest(exe)
        probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
        assert isolated_paths(probe,'cm-analysis');assert not trace.exists() and not arm.exists()
        original_points=([0x711761 if p==0x7116a7 else p for p in POINTS]+[0x711719]) if a.score_margin else POINTS
        if a.distance_adjust:original_points=[0x7118ea if p==0x711761 else p for p in original_points]+[0x7117c4,0x71189b,0x7118b4]
        if a.late_gate:original_points=[0x711a87 if p==0x7118ea else p for p in original_points]+[0x7139cb,0x7119dd,0x711a0f,0x711926,0x7119ba,0x7119c3]
        reader=Reader(wine,probe['pid']);before=reader.read([(f'point-{i}',at,1) for i,at in enumerate(original_points)])
        command=wine+[str(exe),'--attach-decision-full',str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),str(a.calls),'confirmed-isolated-copy-late' if a.require_late else 'confirmed-isolated-copy-margin' if a.require_margin else 'confirmed-isolated-copy'];calls=a.calls
        prefix.with_suffix('.identity.json').write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),probe=probe,target_sha256=TARGET,sources_sha256=hashes,instruction_bytes_before=before),indent=2)+'\n')
    process=subprocess.Popen(command,cwd=ROOT)
    print('Tracing '+label+'; waiting for entry-held capture'+(' (arm only after verifying match screen)' if not a.self_test else ''),flush=True)
    captured=[];previous_plan=None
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
            bundle,table=capture_full(wine,pid,entry,previous_plan,late=a.late_gate)
            previous_plan=[(r['label'],r['address'],r['size']) for r in bundle['records']]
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
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,calls=calls,self_test=a.self_test,require_margin=a.require_margin,require_late=a.require_late,end_exclusive='00711A87' if a.late_gate else '007118EA' if a.distance_adjust else '00711761' if a.score_margin else '007116A7',sources_sha256=hashes,exe_sha256=digest(exe),trace_sha256=digest(trace),fixture_include_sha256=digest(ROOT/'build/decision_full_fixture.inc'))
    dest=test if a.self_test else ROOT/'research/experiments'/f'{label}-capture-result.json';dest.write_text(json.dumps(report,indent=2)+'\n');print('Captured full dispatcher entries='+str(calls),flush=True)
    subprocess.run([sys.executable,'tools/runtime_probe/check_decision_full_capture.py',label,*(['--late-gate'] if a.late_gate else ['--distance-adjust'] if a.distance_adjust else ['--score-margin'] if a.score_margin else [])],cwd=ROOT,check=True)
if __name__=='__main__':main()
