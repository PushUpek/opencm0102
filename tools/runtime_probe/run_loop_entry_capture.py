#!/usr/bin/env python3
"""Acquire raw loop inputs while all game threads are held at 006B98C0."""
import argparse
import atexit
import hashlib
import json
import struct
import subprocess
import time
from pathlib import Path
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT, WINE, CC, TARGET, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--self-test', action='store_true')
    parser.add_argument('--label', default='loop-live-20261026')
    parser.add_argument('--until', choices=['list','candidate','offball'], default='list')
    parser.add_argument('--recovery', action='store_true', help='Capture recovery dependencies at the held root entry')
    parser.add_argument('--choice',action='store_true',help='Capture complete read-only choice graph at the same held root')
    parser.add_argument('--commentary',action='store_true',help='Capture raw commentary queue and definitions at the same held root')
    args = parser.parse_args()
    assert not args.commentary or args.choice
    assert not args.choice or args.recovery
    assert not args.recovery or args.until == 'offball'
    assert args.label.replace('-', '').isalnum()
    exe = ROOT/'build/trace-loop-entry.exe'
    sources = ['tools/runtime_probe/trace_loop_entry.c', 'tools/runtime_probe/trace_match.c',
               'tools/runtime_probe/main.c', 'tools/runtime_probe/run_loop_entry_capture.py','tools/runtime_probe/capture_choice_input.py','tools/runtime_probe/capture_commentary_input.py','tools/runtime_probe/capture_loop_input.py']
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', '-Wl,--disable-dynamicbase', '-Wl,--no-insert-timestamp',
         sources[0], '-lpsapi', '-o', str(exe)])
    hashes = {p:digest(ROOT/p) for p in sources}
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    win = lambda p:'Z:'+str(p).replace('/', '\\')
    test_path = ROOT/'research/experiments/loop-entry-tracer-self-test.json'
    if args.self_test:
        trace = ROOT/'build/loop-entry-engine-self-test.jsonl'
        run(wine+[str(exe), '--self-test', win(trace)])
        rows = [json.loads(s) for s in trace.read_text().splitlines()]
        assert rows[-1] == dict(event='finished', error=0, fixture_hits=16, completed=0, exit_code=0)
        test_path.write_text(json.dumps(dict(engine_fixture_hits=16, child_exit=0,
            sources_sha256=hashes, exe_sha256=digest(exe),
            limitation='Tests inherited breakpoint engine; does not test live entry/exit graph or game equality.'), indent=2)+'\n')
        print('breakpoint engine self-test: 16 hits, detached child exit=0')
        return
    tested = json.loads(test_path.read_text())
    assert tested['sources_sha256'] == hashes and tested['exe_sha256'] == digest(exe)
    assert all(digest(ROOT/p) == TARGET for p in ['game/cm0102.exe','build/runtime-game/cm0102.exe'])
    probe = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe, 'cm-analysis')
    prefix = ROOT/'build'/args.label
    trace, arm = prefix.with_suffix('.jsonl'), prefix.with_suffix('.arm')
    assert not trace.exists() and not arm.exists()
    endpoint = dict(list=0x5b57c0,candidate=0x6bc030,offball=0x7103e0)[args.until]
    prefix.with_suffix('.identity.json').write_text(json.dumps(dict(probe=probe, endpoint=endpoint, target_sha256=TARGET, sources_sha256=hashes),indent=2)+'\n')
    process = subprocess.Popen(wine+[str(exe), '--attach', str(probe['pid']), str(probe['threads'][0]['tid']), win(arm), win(trace), 'confirmed-isolated-copy']+([] if args.until=='list' else [hex(endpoint)]))
    print(f'Attached unarmed; arm only after GUI match verification: {arm}',flush=True)
    reader = Reader(wine, probe['pid'])
    def release_on_error():
        if process.poll() is None:
            Path(str(trace)+'.cancel').touch()
            try:
                process.wait(timeout=30)
            except subprocess.TimeoutExpired:
                print('ERROR: tracer did not confirm cancellation; verify instructions before continuing.',flush=True)
    atexit.register(release_on_error)


    def wait(phase):
        ready = Path(str(trace)+'.'+phase+'.ready')
        start = time.monotonic()
        while not ready.exists() or not ready.stat().st_size:
            assert process.poll() is None, f'tracer exited {process.returncode}'
            assert time.monotonic()-start < 540, 'entry/exit timeout'
            time.sleep(.05)
        return json.loads(ready.read_text())

    entry = wait('entry')
    from capture_loop_input import collect_loop_input
    bundle=collect_loop_input(reader,entry,args,wine,probe,prefix)
    base=entry['match'];rows=bundle['records'];readonly=bundle['readonly_records']
    prefix.with_suffix('.input.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n')
    Path(str(trace)+'.entry.ack').touch()
    exit_row = wait('exit');assert exit_row['match'] == base
    after = reader.read([(r['label'],r['address'],r['size']) for r in rows])
    assert reader.read([(r['label'],r['address'],r['size']) for r in after]) == after
    readonly_after=reader.read([(r['label'],r['address'],r['size']) for r in readonly]) if readonly else []
    assert [{k:v for k,v in r.items() if k!='module'} for r in readonly] == readonly_after, 'read-only choice input changed during root prefix'
    prefix.with_suffix('.output.json').write_text(json.dumps(dict(entry=exit_row,records=after),separators=(',',':'))+'\n')
    Path(str(trace)+'.exit.ack').touch()
    assert process.wait(timeout=30) == 0
    restored = reader.read([('root',0x6b98c0,1),('link',endpoint,1),('rng',0x90cfc0,1)])
    assert [r['hex'] for r in restored] == ['81','0f' if args.until=='list' else '83','51']
    table_rows = reader.read([(f'table-{o}',0xaa2454+o,min(4096,204000-o)) for o in range(0,204000,4096)])
    prefix.with_suffix('.table.bin').write_bytes(b''.join(bytes.fromhex(r['hex']) for r in table_rows))
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored=restored, probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))),indent=2)+'\n')
    print('entry/exit captured with repeated physical reads; restored=3/3',flush=True)


if __name__ == '__main__':
    main()
