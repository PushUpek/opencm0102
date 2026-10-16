#!/usr/bin/env python3
"""Validate and attach a bounded original nearest-candidate tracer."""
import argparse,json,subprocess
from datetime import datetime,timezone
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT,TARGET,WINE,CC,digest,run

POINTS=(0x6c3010,0x6ba0c9,0x6ba0ee,0x6ba653,0x6ba678)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--self-test',action='store_true')
    parser.add_argument('--label',default='selector-live-01')
    parser.add_argument('--calls',type=int,default=100)
    args=parser.parse_args();assert args.label.replace('-','').isalnum() and 1<=args.calls<=1000
    exe=ROOT/'build/trace_selector.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase',
         '-Wl,--no-insert-timestamp','tools/runtime_probe/trace_selector.c','-lpsapi','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    sources=['tools/runtime_probe/trace_selector.c','tools/runtime_probe/run_selector_trace.py','tools/runtime_probe/main.c']
    hashes={p:digest(ROOT/p) for p in sources};test_path=ROOT/'research/experiments/selector-tracer-self-test.json'
    if args.self_test:
        path=ROOT/'build/selector-fixture-verified.jsonl';run(wine+[str(exe),'--self-test',win(path)])
        rows=[json.loads(x) for x in path.read_text().splitlines()]
        entries=[r for r in rows if r['event']=='selection_entry'];exits=[r for r in rows if r['event']=='selection_exit']
        assert [r['call'] for r in entries]==[r['call'] for r in exits]==list(range(16))
        assert len({r['return'] for r in entries})==2
        assert [r['result'] for r in exits]==[1,0]*8
        assert all(r['cw']==0x27f for r in rows if 'cw' in r)
        assert rows[-1]==dict(event='finished',error=0,completed=16,exit_code=0)
        test_path.write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),
            calls=16,dynamic_returns=2,results=[1,0]*8,child_exit=0,sources_sha256=hashes,
            exe_sha256=digest(exe),trace_sha256=digest(path)),indent=2)+'\n')
        print('selector fixture: 16 calls, 2 dynamic returns, alternating AL, x87=027F, child_exit=0');return
    tested=json.loads(test_path.read_text());assert tested['sources_sha256']==hashes and tested['exe_sha256']==digest(exe)
    for p in ('game/cm0102.exe','build/runtime-game/cm0102.exe'):assert digest(ROOT/p)==TARGET
    probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe,'cm-analysis')
    prefix=ROOT/'build'/args.label;trace=prefix.with_suffix('.jsonl');arm=prefix.with_suffix('.arm')
    assert not trace.exists() and not arm.exists()
    reader=Reader(wine,probe['pid']);plan=[(f'point_{i}',a,1) for i,a in enumerate(POINTS)]
    before=reader.read(plan);assert before[0]['hex']=='53'
    prefix.with_suffix('.identity.json').write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),
        probe=probe,target_sha256=TARGET,sources_sha256=hashes,exe_sha256=digest(exe),
        instruction_bytes_before=before,calls_limit=args.calls),indent=2)+'\n')
    print(f'Attaching unarmed; arm only after ordinary match phase is verified: {arm}',flush=True)
    subprocess.run(wine+[str(exe),'--attach-selector',str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),str(args.calls),'confirmed-isolated-copy'],check=True)
    after=reader.read(plan);assert before==after
    probe_after=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert probe_after['pid']==probe['pid'] and isolated_paths(probe_after,'cm-analysis')
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(probe=probe_after,restored_instructions=after),indent=2)+'\n')
    print('selector detached; five instruction sites restored')

if __name__=='__main__':main()
