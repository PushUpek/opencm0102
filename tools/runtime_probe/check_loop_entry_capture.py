#!/usr/bin/env python3
"""Replay the captured root prefix and challenge state/RNG comparisons."""
import argparse
import json
import shutil
import struct
import subprocess
from datetime import datetime, timezone
from run import ROOT, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    prefix = ROOT/'build'/args.label
    run(['python3','tools/runtime_probe/prepare_loop_entry_replay.py',args.label])
    checker = ROOT/'build/check-loop-live'
    run(['/opt/homebrew/bin/odin','build','tools/check_loop_prefix','-o:none','-out:'+str(checker)])
    corpus, table, trace = [prefix.with_suffix('.'+s) for s in ['corpus.bin','table.bin','rng.bin']]
    command = [str(checker),str(corpus),str(table),str(trace)]
    result = subprocess.run(command,cwd=ROOT,capture_output=True,text=True,check=True)
    repeat = subprocess.run(command,cwd=ROOT,capture_output=True,text=True,check=True)
    assert result.stdout == repeat.stdout
    mutations = []
    mutant = prefix.with_suffix('.mutant.bin')
    # Full expected arena, final RNG, queue permutation, and ordered RNG entry.
    for label, source, offset, argument in [
        ('clock',corpus,12+36+1048576+0x8ed0,1),
        ('condition',corpus,12+36+1048576+0x4796+0x35,1),
        ('queue',corpus,12+36+1048576+0x8f7e,1),
        ('final-rng',corpus,12+20,1),
        ('rng-bound',trace,4+12,3),
        ('rng-order',trace,4+20,3),
    ]:
        data = bytearray(source.read_bytes())
        if label == 'rng-order':data[4:24],data[24:44] = data[24:44],data[4:24]
        else:data[offset] ^= 1
        mutant.write_bytes(data)
        bad = command.copy();bad[argument] = str(mutant)
        failed = subprocess.run(bad,cwd=ROOT,capture_output=True,text=True)
        assert failed.returncode == 3, (label,failed.returncode,failed.stderr)
        mutations.append(dict(kind=label,exit=failed.returncode,stderr=failed.stderr))
    mutant.unlink()
    events = [json.loads(line) for line in prefix.with_suffix('.jsonl').read_text().splitlines()]
    draws = len([e for e in events if e['event']=='rng'])
    assert events[-1]['error'] == 0 and events[-1]['draws'] == draws
    cleanup = json.loads(prefix.with_suffix('.cleanup.json').read_text())
    endpoint = json.loads(prefix.with_suffix('.identity.json').read_text()).get('endpoint',0x5b57c0)
    assert [r['hex'] for r in cleanup['restored']] == ['81','0f' if endpoint==0x5b57c0 else '83','51']
    assert digest(table) == 'e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
    report = dict(date=datetime.now(timezone.utc).isoformat(),label=args.label,exit=0,
        stdout=result.stdout,repeat_identical=True,ordered_rng=draws,mutations_detected=mutations,
        restored_instructions=3,scenario_sha256=digest(ROOT/f'research/experiments/{args.label}-scenario.json'),
        corpus_sha256=digest(corpus),table_sha256=digest(table),rng_sha256=digest(trace),
        sources_sha256={str(p.relative_to(ROOT)):digest(p) for directory in
            ['src/sim/match','src/sim/geometry','src/sim/records','src/sim/random','src/sim/penalty','src/sim/numeric','tools/check_loop_prefix']
            for p in sorted((ROOT/directory).glob('*.odin'))},
        limitations=[f'One held live root-entry prefix ending before {endpoint:08X}; not a complete tick.',
                     'PC53 live, no RNG table wrap; ordered bounds/states/PC checked, site addresses retained as original evidence.',
                     'This comparison does not complete one tick, 55 units, G2, or G3.'])
    for name in ['tools/runtime_probe/check_loop_entry_capture.py','tools/runtime_probe/prepare_loop_entry_replay.py']:
        report['sources_sha256'][name] = digest(ROOT/name)
    (ROOT/f'research/experiments/{args.label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(result.stdout+'repeat identical; mutations=6/6; restored=3/3')


if __name__ == '__main__':main()
