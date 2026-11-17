#!/usr/bin/env python3
"""Derive a shorter replay window from recorded returns without inventing an exit arena."""
import argparse
import json
import struct
from pathlib import Path
from run import ROOT, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('roots',type=int)
    parser.add_argument('--derived-context',type=Path,help='Verified opt-in context manifest')
    parser.add_argument('--through-half-time',action='store_true',help='Require exactly one recorded AL4 transition and retain later ordinary returns')
    args = parser.parse_args()
    assert args.label.replace('-','').isalnum() and 1 <= args.roots <= 1200
    stem = ROOT/'build'/args.label
    scenario_path = ROOT/'research/experiments'/(args.label+'-scenario.json')
    scenario = json.loads(scenario_path.read_text())
    assert scenario['corpus_sha256'] == digest(stem.with_suffix('.corpus.bin'))
    replay_corpus=stem.with_suffix('.corpus.bin')
    context_manifest=None
    suffix=''
    if args.derived_context:
        context_manifest=args.derived_context.resolve()
        derived=json.loads(context_manifest.read_text())
        assert derived['label']==args.label
        for key in ('inputs_sha256','outputs_sha256'):
            for name,expected in derived[key].items():assert digest(ROOT/name)==expected
        suffix='-coach'+str(derived['capability'])
        replay_corpus=stem.with_suffix('.coach'+str(derived['capability'])+'.corpus.bin')
        assert str(replay_corpus.relative_to(ROOT)) in derived['outputs_sha256']
    assert scenario['rng_sha256'] == digest(stem.with_suffix('.rng.bin'))
    assert scenario['source_sha256'][str(stem.with_suffix('.jsonl').relative_to(ROOT))] == digest(stem.with_suffix('.jsonl'))
    events = [json.loads(line) for line in stem.with_suffix('.jsonl').read_text().splitlines()]
    stop = next(j for j,e in enumerate(events) if e['event']=='root_return' and e['root']==args.roots-1)
    selected = events[:stop+1]
    samples = [e for e in selected if e['event'] in ('root_entry','root_return')]
    assert [(r['event'],r['root']) for r in samples] == [(kind,root) for root in range(args.roots) for kind in ('root_entry','root_return')]
    statuses=[e for e in samples[1::2] if e['value']!=1]
    if args.through_half_time:
        assert len(statuses)==1 and statuses[0]['value']==4, 'exactly one half-time return required'
        half=statuses[0]
        assert (half['clock'],half['period'])==(495,990)
        before=samples[2*half['root']]
        assert before['period']==495
        if half['root']+1<args.roots:
            after=samples[2*(half['root']+1)]
            assert (after['clock'],after['period'])==(495,990)
        assert all(e['value'] in (1,4) for e in samples[1::2])
    else:
        assert not statuses, 'ordinary windows only; use --through-half-time for a verified AL4 transition'
    draws = sum(e['event']=='rng' for e in selected)
    corpus = replay_corpus.read_bytes()
    magic,count,size = struct.unpack_from('<3I',corpus)
    assert magic in (0x31504d43,0x504c4d43) and count==1 and size==1048576
    row = bytearray(corpus[12:48])
    assert struct.unpack_from('<I',row,32)[0] == 0, 'requires recorded complete root returns'
    state = samples[-1]['state']
    assert (state[1]-0xaa2454)%4 == 0
    struct.pack_into('<3I',row,20,state[0],(state[1]-0xaa2454)//4,state[2])
    struct.pack_into('<I',row,32,0)
    series = stem.with_suffix('.series.bin').read_bytes()
    series_magic,total = struct.unpack_from('<2I',series)
    assert series_magic in (0x33533247,0x34533247) and args.roots<=total
    stride = 24+216+(256 if series_magic==0x34533247 else 0)
    assert len(series)==8+2*total*stride
    rng = stem.with_suffix('.rng.bin').read_bytes()
    assert len(rng)==4+20*struct.unpack_from('<I',rng)[0] and draws<=struct.unpack_from('<I',rng)[0]
    out = ROOT/'build'/(args.label+suffix+'-prefix'+str(args.roots))
    out.with_suffix('.corpus.bin').write_bytes(struct.pack('<3I',0x31504d43,1,size)+row+corpus[48:48+size])
    out.with_suffix('.series.bin').write_bytes(struct.pack('<2I',series_magic,args.roots)+series[8:8+2*args.roots*stride])
    out.with_suffix('.rng.bin').write_bytes(struct.pack('<I',draws)+rng[4:4+draws*20])
    sources = [stem.with_suffix('.'+suffix) for suffix in ['jsonl','corpus.bin','rng.bin','series.bin']]+[scenario_path]
    if context_manifest:sources += [context_manifest,replay_corpus]
    report = dict(source_label=args.label,roots=args.roots,ordered_rng=draws,clock=[samples[0]['clock'],samples[-1]['clock']],
                  source_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},
                  output_sha256={str(out.with_suffix('.'+s).relative_to(ROOT)):digest(out.with_suffix('.'+s)) for s in ['corpus.bin','series.bin','rng.bin']},
                  scope='Derived replay window of actual recorded returns, preserving the original held entry. No terminal arena or exit registry exists for this shorter window; it is not G2 acceptance.')
    if args.through_half_time:
        report['half_time']={k:half[k] for k in ('root','clock','period','value')}
        report['scope']+=' Includes one recorded half-time return and checks its clock/period transition; the replay must independently reproduce AL4.'
    (ROOT/'research/experiments'/(out.name+'-window.json')).write_text(json.dumps(report,indent=2)+'\n')
    print(out.name,'roots='+str(args.roots),'ordered_rng='+str(draws))


if __name__ == '__main__':main()
