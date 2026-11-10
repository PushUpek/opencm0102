#!/usr/bin/env python3
"""Execute original choice on an exported port state, with held raw dependencies.

This is a diagnostic reconstruction, not a new live capture. Exported inputs
are PREFIX-arena.bin, PREFIX-config.json and PREFIX-frame.bin.
"""
import argparse
import json
import struct
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'penalty_oracle'))
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('prefix', help='repository-relative exported-state prefix')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    prefix = (ROOT / args.prefix).resolve()
    assert prefix.is_relative_to(ROOT / 'build')
    source_path = ROOT / 'build' / (args.label + '.input.json')
    scenario_path = ROOT / 'research/experiments' / (args.label + '-scenario.json')
    source = json.loads(source_path.read_text())
    scenario = json.loads(scenario_path.read_text())
    arena_path = prefix.with_name(prefix.name + '-arena.bin')
    config_path = prefix.with_name(prefix.name + '-config.json')
    frame_path = prefix.with_name(prefix.name + '-frame.bin')
    arena = bytearray(arena_path.read_bytes())
    config = json.loads(config_path.read_text())
    frame = frame_path.read_bytes()
    assert len(arena) == 1048576 and len(frame) == 768
    assert digest(ROOT / 'game/cm0102.exe') == TARGET
    for index, player in enumerate(config['players']):
        assert bytes(player['data']) == arena[0x4796+index*446:0x4796+(index+1)*446]
    arena = arena[:65536]
    base = source['entry']['match']
    assert scenario['entry']['match'] == base
    inverse = {0x20000000+offset: int(address) for address, offset in scenario['external_locations'].items()}
    # Only fields typed by the preparation manifest are relocated, never an
    # arbitrary byte sequence that happens to resemble a pointer.
    for offset in scenario['pointer_fields']:
        value, = struct.unpack_from('<I', arena, offset)
        if 0x20000000 <= value < 0x20010000:
            value = base + value - 0x20000000
        elif value in inverse:
            value = inverse[value]
        else:
            assert not 0x20000000 <= value < 0x20100000, (offset, value)
        struct.pack_into('<I', arena, offset, value)
    subject = 0x4796 + config['subject']*446
    assert struct.unpack_from('<I', arena, 0xf582)[0] == base+subject
    outputs = sum(frame[offset] << (8*index) for index, offset in enumerate((0x8c, 0x54, 0x94, 0x98)))
    rng = config['random']
    cw = source['entry']['cw']
    precision = {0: 24, 2: 53, 3: 64}[(cw >> 8) & 3]
    assert config['precision'] in (precision, 'Bits_'+str(precision))
    header = [base, struct.unpack_from('<H', arena, subject+0x29)[0],
              rng['crt'], rng['index'], rng['bias'], cw, outputs, 0, 0, 0]
    records = source['records'] + source['readonly_records']
    raw = bytearray(struct.pack('<10I', *header) + struct.pack('<I', len(records)))
    for row in records:
        data = bytes.fromhex(row['hex'])
        if row['label'].startswith('match-'):
            offset = row['address']-base
            assert 0 <= offset <= 65536-len(data)
            data = arena[offset:offset+len(data)]
        raw += struct.pack('<II', row['address'], len(data)) + data
    native_input = prefix.with_name(prefix.name + '-native-input.bin')
    native_input.write_bytes(raw)
    loader = (ROOT/'tools/penalty_oracle/main.c').read_text().replace(
        'VirtualAlloc(NULL,nt->OptionalHeader.SizeOfImage,MEM_RESERVE|MEM_COMMIT',
        'VirtualAlloc((void*)0x20000000,nt->OptionalHeader.SizeOfImage,MEM_RESERVE|MEM_COMMIT')
    (ROOT/'build/choice_snapshot_loader.h').write_text(loader)
    shared = (ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){', 1)[0]
    (ROOT/'build/choice_snapshot_shared.h').write_text(shared.replace('#include "main.c"', '#include "choice_snapshot_loader.h"'))
    exe = ROOT/'build/replay_loop_choice_state.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function', '-Wno-misleading-indentation',
         '-Ibuild', '-Itools/penalty_oracle', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/replay_choice_snapshot.c', '-o', str(exe)])
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    outputs = [prefix.with_name(prefix.name + suffix) for suffix in ('-native-stages.json', '-native-repeat.json')]
    for output in outputs:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(native_input), win(output)])
    assert outputs[0].read_bytes() == outputs[1].read_bytes()
    native = json.loads(outputs[0].read_text())
    result_path = prefix.with_name(prefix.name + '-result.json')
    port = json.loads(result_path.read_text())
    best = port['choice']['best']
    selected = 0 if not best['candidate_token'] else base+0x4796+(best['candidate_token']-1)*446
    assert native['selected'] == selected and native['score'] == best['score']
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = [source_path, scenario_path, arena_path, config_path, frame_path, result_path, native_input, outputs[0]]
    code = ['tools/runtime_probe/replay_loop_choice_state.py', 'tools/penalty_oracle/replay_choice_snapshot.c',
            'tools/penalty_oracle/choice_caller.c', 'tools/penalty_oracle/choice_relocations.inc', 'tools/penalty_oracle/main.c']
    report = dict(date=datetime.now(timezone.utc).isoformat(), label=args.label, target_sha256=TARGET,
                  subject=config['subject'], clock=struct.unpack_from('<h', arena, 0x8ed0)[0],
                  native_score=native['score'], port_score=best['score'], selected=selected,
                  repeat_identical=True, baseline_observer_equal=True,
                  inputs_sha256={str(path.relative_to(ROOT)): digest(path) for path in sources},
                  sources_sha256={name: digest(ROOT/name) for name in code},
                  scope='Original choice on exported port state and held external records. This does not establish equality with the unrecorded live choice-entry state or locate where that state diverged.')
    path = ROOT/'research/experiments'/(prefix.name+'-native-replay.json')
    path.write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps({key: report[key] for key in ('subject', 'clock', 'native_score', 'port_score', 'repeat_identical')}))


if __name__ == '__main__':
    main()
