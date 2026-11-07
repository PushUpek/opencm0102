#!/usr/bin/env python3
"""Read immutable commentary texts and cached font metrics after a live trace."""
import argparse
import json
import struct
from datetime import datetime, timezone
from run import ROOT, TARGET, WINE, digest, run
from capture_match import isolated_paths
from capture_session import Reader


def u32(raw, offset=0):
    return struct.unpack_from('<I', raw, offset)[0]


def collect(reader, source, events):
    definitions = [r for r in source['readonly_records'] if r['label'].startswith('commentary-definitions-')]
    assert reader.read([(r['label'], r['address'], r['size']) for r in definitions]) == definitions_without_module(definitions)
    raw = b''.join(bytes.fromhex(r['hex']) for r in definitions)
    assert len(raw) == 677*18
    keys = set()
    for event in events:
        if event['event'] in ('root_entry', 'root_return'):
            ring = bytes.fromhex(event['queue_ring'])
            for slot in range(12):
                code, variant = struct.unpack_from('<Hh', ring, 0x30+14*slot)
                code &= 0x7fff
                if 0x1f40 <= code < 0x1f40+677 and 0 <= variant < struct.unpack_from('<h', raw, (code-0x1f40)*18+12)[0]:
                    keys.add((code, variant))
        if event['event'] in ('formatter_width', 'outside_rng') and 'rendered_code' in event:
            keys.add((event['rendered_code'], event['rendered_variant']))
    pointers = reader.add([(f'{code:04x}-{variant}', u32(raw, (code-0x1f40)*18+8)+variant*272+0x108, 4)
                           for code, variant in sorted(keys)])
    pending = {label: u32(data) for label, data in pointers.items()}
    starts = pending.copy()
    texts = {label:bytearray() for label in pending}
    for step in range(16):
        if not pending:break
        chunks = reader.add([(f'text-{label}-{step}', address, min(512, 4096-address%4096)) for label,address in pending.items()])
        following = {}
        for label,address in pending.items():
            data = chunks[f'text-{label}-{step}']
            end = data.find(b'\0')
            texts[label].extend(data if end < 0 else data[:end])
            if end < 0:following[label] = address+len(data)
        pending = following
    assert not pending, 'unterminated commentary template'
    templates = [dict(label=label,address=starts[label],size=len(data),hex=data.hex()) for label,data in texts.items()]

    measured = [e for e in events if e['event'] == 'formatter_width']
    assert measured and {e['font'] for e in measured} == {5}, 'collector supports the measured font-5 path'
    font_records = reader.add([('font_mode',0x9cc2c4,4),('font_5',0xaebdfc,4)])
    assert struct.unpack('<i',font_records['font_mode'])[0] != -1
    descriptor_address = u32(font_records['font_5'])
    descriptor = reader.add([('font_descriptor',descriptor_address,35)])['font_descriptor']
    count = u32(descriptor,0x1f)
    assert 1 <= count <= 4096
    table_address = u32(descriptor,0x1b)
    table = b''.join(reader.add([(f'glyph-table-{offset}',table_address+offset,min(4096,count*4-offset))])[f'glyph-table-{offset}']
                     for offset in range(0,count*4,4096))
    addresses = struct.unpack('<'+str(count)+'I',table)
    assert len(set(addresses)) == count
    all_glyphs = reader.add([(f'glyph_{index}',address,33) for index,address in enumerate(addresses)])
    glyphs = []
    seen = {}
    for row in reader.records:
        if row['label'] not in all_glyphs:continue
        data = bytes.fromhex(row['hex'])
        if data[0x1c]&31 != 0 or data[0x1e] != 18:continue
        code = struct.unpack_from('<H',data,0x1f)[0]
        metrics = tuple(struct.unpack_from('<i',data,offset)[0] for offset in (0,8,0x18))
        if code in seen:
            assert seen[code] == metrics
        else:
            seen[code] = metrics;glyphs.append(row)
    assert glyphs
    repeated = reader.read([(r['label'],r['address'],r['size']) for r in reader.records])
    assert repeated == reader.records, 'immutable formatter inputs changed during read'
    assert reader.read([(r['label'],r['address'],r['size']) for r in definitions]) == definitions_without_module(definitions)
    return dict(template_pointers=[r for r in reader.records if r['label'] in pointers],templates=templates,
                raw_records=reader.records,font_metrics=dict(font=5,glyphs=glyphs,
                    font_records=[r for r in reader.records if r['label'] in ('font_mode','font_5','font_descriptor')],
                    scope='Style 0, size 18 cached metrics, read twice after capture in the same isolated process.'))


def definitions_without_module(rows):
    return [{key:value for key,value in row.items() if key != 'module'} for row in rows]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    assert args.label.replace('-','').isalnum()
    stem = ROOT/'build'/args.label
    trace = stem.with_suffix('.jsonl')
    identity = json.loads(stem.with_suffix('.identity.json').read_text())
    source = json.loads(stem.with_suffix('.input.json').read_text())
    wine = [WINE,'--bottle','cm-analysis','--no-update','--no-gui']
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    probe = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe,'cm-analysis') and probe['pid'] == identity['probe']['pid']
    events = [json.loads(line) for line in trace.read_text().splitlines()]
    result = collect(Reader(wine,probe['pid']),source,events)
    result.update(date=datetime.now(timezone.utc).isoformat(),pid=probe['pid'],source_sha256=digest(trace),
                  input_sha256=digest(stem.with_suffix('.input.json')),target_sha256=TARGET,
                  scope='Immutable renderer inputs read twice after the trace in the same isolated PID; no mutable match state supplied.',
                  sources_sha256={'tools/runtime_probe/capture_loop_formatter_context.py':digest(ROOT/'tools/runtime_probe/capture_loop_formatter_context.py')})
    destination = ROOT/'research/experiments'/(args.label+'-formatter-context.json')
    assert not destination.exists()
    destination.write_text(json.dumps(result,separators=(',',':'))+'\n')
    print('templates',len(result['templates']),'glyphs',len(result['font_metrics']['glyphs']),'repeated_read_identical=true')


if __name__ == '__main__':main()
