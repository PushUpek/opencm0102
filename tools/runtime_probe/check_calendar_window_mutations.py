#!/usr/bin/env python3
"""Check actual saved calendar window and fail on deliberate data mutations."""
import hashlib
import json
import subprocess
from pathlib import Path
from run import ROOT


def main():
    checks = json.loads((ROOT/'tools/audit/checks.json').read_text())['checks']
    checker = ROOT/'build/g2-calendar-loop-checker'
    results = []
    def run(check, mutation, args):
        p = subprocess.run([str(checker), *args], cwd=ROOT, capture_output=True, text=True)
        results.append(dict(check=check['id'], mutation=mutation, exit=p.returncode,
                            stdout=p.stdout, stderr=p.stderr))
        print(check['id'], mutation, p.returncode, flush=True)
        assert p.returncode == (0 if mutation == 'baseline' else 3), (mutation, p.stdout, p.stderr)
    for name in ['loop_g4_live_20261108i_prefix25', 'loop_g4_live_20261108i_partial20588']:
        c = next(c for c in checks if c['id'] == name)
        args = [c['corpus'], *c['args']]
        run(c, 'baseline', args)
        if 'partial' in name:
            for kind, argidx, offset in [('rng_extended', 2, 4+20000*20+12),
                                         ('physical_last_entry', 5, 8+50*496+240),
                                         ('boundary', 0, 44)]:
                b = bytearray((ROOT/args[argidx]).read_bytes())
                b[offset] ^= 1
                dst = ROOT/('build/g2-calendar-'+kind+'.bin')
                dst.write_bytes(b)
                changed = args.copy()
                changed[argidx] = str(dst)
                run(c, kind, changed)
        else:
            d = json.loads((ROOT/args[4]).read_text())
            assert d['calendar_unknown']
            d['calendar_unknown'] = False
            dst = ROOT/'build/g2-calendar-known-empty.json'
            dst.write_text(json.dumps(d))
            changed = args.copy()
            changed[4] = str(dst)
            run(c, 'known_empty_calendar', changed)
    paths = [checker, ROOT/'tools/check_loop_prefix/main.odin', Path(__file__)]
    report = dict(sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},
                  results=results, scope='Actual saved window baselines, explicit unknown-calendar requirement and mutations beyond prior root 4. Source artifacts preserved.')
    (ROOT/'research/experiments/g4-live-20261108i-calendar-window-mutations.json').write_text(json.dumps(report, indent=2)+'\n')


if __name__ == '__main__':
    main()
