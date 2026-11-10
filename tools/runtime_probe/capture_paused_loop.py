#!/usr/bin/env python3
"""Synthetic root invocation input from a stable paused game; not a live root hit."""
import argparse,json,struct
from types import SimpleNamespace
from capture_session import Reader
from capture_match import isolated_paths
from capture_loop_input import collect_loop_input
from run import ROOT,WINE,TARGET,digest,run

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('label');parser.add_argument('--reference',required=True)
    parser.add_argument('--match',type=lambda value:int(value,0),help='Fresh match address verified by the process scanner')
    parser.add_argument('--direction-context',action='store_true')
    parser.add_argument('--restart-context',action='store_true')
    parser.add_argument('--restart-calendar',action='store_true')
    parser.add_argument('--coach-history',action='store_true')
    args=parser.parse_args()
    assert not args.restart_calendar or args.restart_context
    assert args.label.replace('-','').isalnum() and args.reference.replace('-','').isalnum()
    prefix=ROOT/'build'/args.label;reference=ROOT/'build'/args.reference
    assert not prefix.with_suffix('.input.json').exists()
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
    assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
    probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe,'cm-analysis')
    reader=Reader(wine,probe['pid']);match=args.match or json.loads(reference.with_suffix('.input.json').read_text())['entry']['match']
    entry=dict(match=match,cw=probe['threads'][0]['x87_control_word'],state=[probe['random']['crt'],probe['random']['cursor_va'],probe['random']['bias']],argument=1,**{'return':0})
    bundle=collect_loop_input(reader,entry,SimpleNamespace(until='offball',recovery=True,choice=True,commentary=True,direction_context=args.direction_context,restart_context=args.restart_context,restart_calendar=args.restart_calendar,coach_history=args.coach_history),wine,probe,prefix)
    physical=[{k:v for k,v in r.items()if k!='module'}for r in bundle['records']]
    assert reader.read([(r['label'],r['address'],r['size'])for r in physical])==physical
    expected=[{k:v for k,v in r.items()if k!='module'} for r in bundle['readonly_records']]
    assert reader.read([(r['label'],r['address'],r['size'])for r in expected])==expected
    after=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert after['pid']==probe['pid'] and after['random']==probe['random']
    bundle['provenance']=dict(kind='synthetic root invocation from paused live snapshot',reference_label=args.reference,reference_input_sha256=digest(reference.with_suffix('.input.json')),method='All raw state and readonly regions reread after collection; unchanged PRNG. No root breakpoint hit, no live execution claimed.')
    prefix.with_suffix('.input.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n')
    prefix.with_suffix('.identity.json').write_text(json.dumps(dict(probe=probe,target_sha256=TARGET,synthetic=True),indent=2)+'\n')
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored=[],debugger_attached=False,probe=after),indent=2)+'\n')
    prefix.with_suffix('.jsonl').write_text(json.dumps(dict(event='finished',error=0,draws=0))+'\n')
    rows=reader.read([(f'random-{o}',0xaa2454+o,min(4096,204000-o))for o in range(0,204000,4096)])
    prefix.with_suffix('.table.bin').write_bytes(b''.join(bytes.fromhex(r['hex'])for r in rows))
    print(args.label,'state',len(bundle['records']),'readonly',len(expected),'stable; synthetic invocation only',flush=True)
if __name__=='__main__':main()
