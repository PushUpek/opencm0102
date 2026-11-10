#!/usr/bin/env python3
"""Keep actual root samples and RNG, ending within the next recorded root."""
import argparse
import json
import struct
from pathlib import Path
from run import ROOT, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--derived-context',type=Path,help='Verified opt-in context manifest')
    parser.add_argument('--gate-report',type=Path,help='Use an explicit preserved gate report')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT/'build'/args.label
    gate_path = ROOT/'research/experiments'/(args.label+'-gate-check.json')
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
        gate_path=ROOT/'research/experiments'/(args.label+suffix+'-gate-check.json')
    if args.gate_report:gate_path=args.gate_report.resolve()
    scenario_path = ROOT/'research/experiments'/(args.label+'-scenario.json')
    gate = json.loads(gate_path.read_text())
    scenario = json.loads(scenario_path.read_text())
    assert gate['trace_sha256'] == digest(stem.with_suffix('.jsonl'))
    assert scenario['corpus_sha256'] == digest(stem.with_suffix('.corpus.bin'))
    assert scenario['rng_sha256'] == digest(stem.with_suffix('.rng.bin'))
    assert not gate.get('odin_first_rng_divergence')
    evidence = gate['g3_evidence']
    complete, draws = evidence['complete_roots'], evidence['ordered_rng']
    boundary = int(evidence['first_boundary'], 16)
    assert 1 <= complete < 1200 and boundary and evidence['boundary_root'] == complete
    events = [json.loads(line) for line in stem.with_suffix('.jsonl').read_text().splitlines()]
    samples = [e for e in events if e['event'] in ('root_entry', 'root_return')][:2*complete+1]
    assert [(s['event'], s['root']) for s in samples] == [(kind, root) for root in range(complete) for kind in ('root_entry', 'root_return')]+[('root_entry', complete)]
    assert all(s['value'] == 1 for s in samples[1::2])
    root_draws = []
    current_root = None
    for event in events:
        if event['event'] == 'root_entry':
            current_root = event['root']
        if event['event'] == 'rng':
            root_draws.append(dict(event, root=current_root))
    assert root_draws[draws-1]['root'] == complete == root_draws[draws]['root']
    assert root_draws[draws]['site'] == int(evidence['next_native_rng_site'], 16)
    corpus = replay_corpus.read_bytes()
    magic, count, size = struct.unpack_from('<3I', corpus)
    assert magic in (0x31504d43, 0x504c4d43) and count == 1 and size == 1048576
    row = bytearray(corpus[12:48])
    flags, = struct.unpack_from('<I', row, 4)
    struct.pack_into('<I', row, 4, (flags & ~0xff0000) | (complete << 16))
    state = root_draws[draws]['state']
    assert (state[1]-0xaa2454) % 4 == 0
    struct.pack_into('<3I', row, 20, state[0], (state[1]-0xaa2454)//4, state[2])
    struct.pack_into('<I', row, 32, boundary)
    series = stem.with_suffix('.series.bin').read_bytes()
    series_magic, total = struct.unpack_from('<2I', series)
    stride = 24+216+40+216
    assert series_magic == 0x34533247 and complete < total and len(series) == 8+2*total*stride
    rng = stem.with_suffix('.rng.bin').read_bytes()
    assert len(rng) == 4+20*struct.unpack_from('<I', rng)[0]
    assert struct.unpack_from('<3I', rng, 4+draws*20) == (state[0], (state[1]-0xaa2454)//4, state[2])
    out = ROOT/'build'/(args.label+suffix+'-partial'+str(draws))
    out.with_suffix('.corpus.bin').write_bytes(struct.pack('<3I', 0x31504d43, 1, size)+row+corpus[48:48+size])
    out.with_suffix('.series.bin').write_bytes(struct.pack('<2I', 0x35533247, complete+1)+series[8:8+(2*complete+1)*stride])
    out.with_suffix('.rng.bin').write_bytes(struct.pack('<I', draws)+rng[4:4+draws*20])
    # Canonical gate reports change as the port advances. Keep the exact report
    # used by this derivation so a later replay cannot erase its provenance.
    gate_snapshot = out.with_suffix('.source-gate.json')
    gate_bytes = gate_path.read_bytes()
    assert not gate_snapshot.exists() or gate_snapshot.read_bytes() == gate_bytes, 'Preserve differing gate snapshot'
    gate_snapshot.write_bytes(gate_bytes)
    sources = [stem.with_suffix('.'+s) for s in ['jsonl', 'corpus.bin', 'rng.bin', 'series.bin']]+[scenario_path, gate_snapshot]
    if context_manifest:sources += [context_manifest,replay_corpus]
    report = dict(source_label=args.label, canonical_gate_report=str(gate_path.relative_to(ROOT)), complete_roots=complete, ordered_rng=draws, boundary=f'{boundary:08X}',
                  physical_samples=len(samples), source_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},
                  output_sha256={str(out.with_suffix('.'+s).relative_to(ROOT)):digest(out.with_suffix('.'+s)) for s in ['corpus.bin', 'series.bin', 'rng.bin']},
                  scope='Actual complete roots plus the next held root entry and an ordered RNG prefix. No synthetic terminal sample or arena; not another completed root or G2 acceptance.')
    (ROOT/'research/experiments'/(out.name+'-window.json')).write_text(json.dumps(report, indent=2)+'\n')
    print(out.name, 'complete_roots='+str(complete), 'ordered_rng='+str(draws))


if __name__ == '__main__':
    main()
