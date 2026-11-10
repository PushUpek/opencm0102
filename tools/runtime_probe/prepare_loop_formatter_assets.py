#!/usr/bin/env python3
"""Derive formatter inputs from local event text and preserved font metrics."""
import argparse
import json
import struct
from run import ROOT, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--font-source', action='append')
    parser.add_argument('--templates-only',action='store_true',help='Use CFG text without font metrics; requires no measured widths')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT/'build'/args.label
    trace = stem.with_suffix('.jsonl')
    events = [json.loads(line) for line in trace.read_text().splitlines()]
    cfg = ROOT/'game/Data/events_eng.cfg'
    texts = {}
    code = None
    for line in cfg.read_bytes().splitlines():
        if line.startswith(b'='):
            code = 8000+int(line[1:].split(b',')[0])
            variant = 0
        elif line.startswith(b'G '):
            key = (code, variant)
            assert key not in texts
            texts[key] = line[2:]
            variant += 1
    source = json.loads(stem.with_suffix('.input.json').read_text())
    definitions = b''.join(bytes.fromhex(r['hex']) for r in source['readonly_records'] if r['label'].startswith('commentary-definitions-'))
    assert len(definitions) == 677*18
    keys = set()
    for event in events:
        if event['event'] in ('root_entry', 'root_return'):
            ring = bytes.fromhex(event['queue_ring'])
            for slot in range(12):
                c, v = struct.unpack_from('<Hh', ring, 0x30+14*slot)
                c &= 0x7fff
                if 8000 <= c < 8677 and 0 <= v < struct.unpack_from('<h', definitions, (c-8000)*18+12)[0]:
                    keys.add((c, v))
        if 'rendered_code' in event:
            keys.add((event['rendered_code'], event['rendered_variant']))
    measured = [e for e in events if e['event'] == 'formatter_width']
    if args.templates_only:
        assert not measured and not args.font_source, 'Templates-only mode cannot supply or replace measured font inputs'
    else:
        assert measured and {e['font'] for e in measured} == {5}
    for event in measured:
        text = texts[(event['rendered_code'], event['rendered_variant'])]
        fragment = text.split(b'|')[max(0, event['rendered_fragment'])]
        assert fragment == bytes.fromhex(event['text_hex']), 'CFG does not reproduce recorded renderer input'
    font_sources = args.font_source or ['gates-live-20261107-refresh', 'gates-live-20261106-full-regulation', 'gates-live-20261106-halftime-edge']
    glyphs, metrics, origins = {}, {}, {}
    for label in ([] if args.templates_only else font_sources):
        path = ROOT/'research/experiments'/(label+'-formatter-context.json')
        context = json.loads(path.read_text())
        identity_path = ROOT/'build'/(label+'.identity.json')
        identity = json.loads(identity_path.read_text())
        assert identity['target_sha256'] == digest(ROOT/'game/cm0102.exe')
        assert context['source_sha256'] == digest(ROOT/'build'/(label+'.jsonl'))
        if 'target_sha256' in context:
            assert context['target_sha256'] == identity['target_sha256']
        font = context['font_metrics']
        assert font['font'] == 5
        origins[str(path.relative_to(ROOT))] = digest(path)
        origins[str(identity_path.relative_to(ROOT))] = digest(identity_path)
        for row in font['glyphs']:
            raw = bytes.fromhex(row['hex'])
            c, = struct.unpack_from('<H', raw, 31)
            value = tuple(struct.unpack_from('<i', raw, at)[0] for at in (0, 8, 24))
            assert c not in metrics or metrics[c] == value, 'Conflicting shared font metrics'
            metrics[c], glyphs[c] = value, row
    # Queue snapshots also retain unrendered slots and fragment separators.
    # Require complete metrics for measured strings; the runtime rejects an
    # unknown glyph if a later branch actually attempts to render it.
    needed = {c for event in measured for c in bytes.fromhex(event['text_hex'])}
    assert needed <= glyphs.keys(), ('Missing font glyphs', sorted(needed-glyphs.keys()))
    destination = ROOT/'research/experiments'/(args.label+'-formatter-context.json')
    result = dict(kind='derived immutable formatter assets', source_sha256=digest(trace),
                  pid=events[0]['pid'], target_sha256=digest(ROOT/'game/cm0102.exe'),
                  templates=[dict(label=f'{c:04x}-{v}', size=len(texts[(c,v)]), hex=texts[(c,v)].hex()) for c,v in sorted(keys)],
                  font_metrics=dict(font=5, glyphs=[glyphs[c] for c in sorted(glyphs)],
                                    scope='Shared preserved style-0 size-18 font metrics; no new process read.'),
                  provenance=dict(event_file=str(cfg.relative_to(ROOT)), event_file_sha256=digest(cfg),
                                  font_contexts_sha256=origins, recorded_texts_verified=len(measured),
                                  scope='PID identifies the consumer trace, not the origin of the reused font rows. All recorded raw template fragments match the CFG. Native width outputs are verification only, never used as replay input.'))
    if args.templates_only:
        result['templates_only']=True
        result['font_metrics']=dict(glyphs=[],scope='No font selection or metrics supplied; replay must reject any reached width calculation.')
        result['provenance']['scope']='Local immutable CFG text plus captured code/variant definitions. No native text or font measurement is claimed. Exact native ring transitions are checked separately.'
    data = (json.dumps(result, indent=2)+'\n').encode()
    assert not destination.exists() or destination.read_bytes() == data, 'Preserve differing existing formatter context'
    destination.write_bytes(data)
    print(args.label, 'templates='+str(len(keys)), 'glyphs='+str(len(glyphs)), 'recorded_texts_verified='+str(len(measured)))


if __name__ == '__main__':
    main()
