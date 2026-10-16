#!/usr/bin/env python3
"""Capture one real caller's inputs and output while debugger events hold all game threads."""
import argparse
import json
import subprocess
import time
from datetime import datetime, timezone
from capture_entry_dependencies import capture
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT, TARGET, WINE, CC, digest, run


def wait_file(path, process, timeout=120):
    start = time.monotonic()
    while not path.exists() or not path.stat().st_size:
        assert process.poll() is None, 'Tracer ended before handshake'
        assert time.monotonic()-start < timeout, 'Handshake timeout'
        time.sleep(.05)
    return json.loads(path.read_text())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--self-test', action='store_true')
    parser.add_argument('--label', default='entry-call-01')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    exe = ROOT/'build/trace_entry.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wl,--image-base,0x10000000',
         '-Wl,--disable-dynamicbase', '-Wl,--no-insert-timestamp',
         'tools/runtime_probe/trace_entry.c', '-lpsapi', '-o', str(exe)])
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    sources = ['tools/runtime_probe/trace_entry.c', 'tools/runtime_probe/trace_match.c',
               'tools/runtime_probe/main.c', 'tools/runtime_probe/run_entry_capture.py',
               'tools/runtime_probe/capture_entry_dependencies.py',
               'tools/runtime_probe/build_refresh_input.py', 'tools/runtime_probe/capture_session.py',
               'tools/runtime_probe/capture_links.py', 'tools/runtime_probe/capture_context.py']
    hashes = {p: digest(ROOT/p) for p in sources}
    test_path = ROOT/'research/experiments/entry-tracer-self-test.json'
    if args.self_test:
        trace = ROOT/'build/entry-fixture.jsonl'
        run(wine+[str(exe), '--self-test-software-attach', win(trace)])
        rows = [json.loads(x) for x in trace.read_text().splitlines()]
        assert rows[-1] == {'event': 'finished', 'error': 0, 'fixture_hits': 16, 'completed': 0, 'exit_code': 0}
        assert [(r['point'], r['arg']) for r in rows if r['event'] == 'fixture_hit'] == [
            (p, a) for i in range(1, 5) for p, a in ((0, i), (1, 50), (1, 20), (1, 25))]
        gate = ROOT/'build'/('gate-fixture-'+str(time.time_ns()))
        process = subprocess.Popen(wine+[str(exe), '--gate-self-test', win(gate)])
        for phase in ('entry', 'exit'):
            row = wait_file(ROOT/(str(gate)+'.'+phase+'.ready'), process)
            assert row == {'phase': phase, 'object': 123, 'match': 456}
            ROOT.joinpath(str(gate)+'.'+phase+'.ack').touch()
        assert process.wait(timeout=10) == 0
        test_path.write_text(json.dumps({'date': datetime.now(timezone.utc).isoformat(),
            'ordered_fixture_hits': 16, 'child_exit': 0, 'gate_phases': ['entry', 'exit'],
            'sources_sha256': hashes, 'exe_sha256': digest(exe)}, indent=2)+'\n')
        print('entry tracer: attach fixture=16 hits, child_exit=0, entry/exit handshake passed')
        return
    tested = json.loads(test_path.read_text())
    assert tested['sources_sha256'] == hashes and tested['exe_sha256'] == digest(exe)
    assert all(digest(ROOT/p) == TARGET for p in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'))
    probe = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe, 'cm-analysis')
    prefix = ROOT/'build'/args.label
    trace, arm = prefix.with_suffix('.jsonl'), prefix.with_suffix('.arm')
    assert not trace.exists() and not arm.exists()
    identity = dict(date=datetime.now(timezone.utc).isoformat(), probe=probe,
                    target_sha256=TARGET, sources_sha256=hashes, exe_sha256=digest(exe))
    prefix.with_suffix('.identity.json').write_text(json.dumps(identity, indent=2)+'\n')
    process = subprocess.Popen(wine+[str(exe), '--attach-software', str(probe['pid']),
        str(probe['threads'][0]['tid']), win(arm), win(trace), '1', 'confirmed-isolated-copy'])
    print(f'Attached unarmed; GUI phase must be verified before creating {arm}', flush=True)
    entry = wait_file(ROOT/(str(trace)+'.gate.entry.ready'), process, timeout=600)
    print('Entry held: collecting complete dependency graph', flush=True)
    snapshot, bundle = capture(wine, probe, entry['match'])
    index, remainder = divmod(entry['object']-entry['match']-0x4796, 0x1be)
    assert remainder == 0
    bundle['cases'] = [c for c in bundle['cases'] if c['index'] == index]
    assert len(bundle['cases']) == 1
    prefix.with_suffix('.snapshot.json').write_text(json.dumps(snapshot, separators=(',', ':'))+'\n')
    prefix.with_suffix('.input.json').write_text(json.dumps(bundle, separators=(',', ':'), allow_nan=False)+'\n')
    ROOT.joinpath(str(trace)+'.gate.entry.ack').touch()
    exit_ = wait_file(ROOT/(str(trace)+'.gate.exit.ready'), process)
    assert exit_['object'] == entry['object'] and exit_['match'] == entry['match']
    reader = Reader(wine, probe['pid'])
    result = reader.read([('player', entry['object'], 0x1a2), ('counters', entry['match']+0xaf, 2),
                          ('crt', 0xad6c30, 4), ('cursor', 0xde1f60, 4), ('bias', 0xde1f5c, 4)])
    assert reader.read([(r['label'],r['address'],r['size']) for r in result]) == result
    prefix.with_suffix('.output.json').write_text(json.dumps(result, indent=2)+'\n')
    ROOT.joinpath(str(trace)+'.gate.exit.ack').touch()
    assert process.wait(timeout=30) == 0
    restored = reader.read([(f'point_{i}',a,1) for i,a in enumerate((0x6eecb0,0x6ec010,0x90cfc0,0x6f05be))])
    assert [r['hex'] for r in restored] == ['83','83','51','5f']
    prefix.with_suffix('.cleanup.json').write_text(json.dumps({'restored_instructions':restored},indent=2)+'\n')
    print('Captured entry dependencies and live output; detached, instructions restored=4/4')


if __name__ == '__main__':
    main()
