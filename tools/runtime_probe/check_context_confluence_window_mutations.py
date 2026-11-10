#!/usr/bin/env python3
"""Check actual saved confluence window and fail on deliberate data mutations."""
import hashlib
import json
import subprocess
from pathlib import Path
from run import ROOT


def main():
    checks = json.loads((ROOT/'tools/audit/checks.json').read_text())['checks']
    checker = ROOT/'build/g2-context-confluence-loop-checker'
    results = []
    def run(check, mutation, args):
        p = subprocess.run([str(checker), *args], cwd=ROOT, capture_output=True, text=True)
        results.append(dict(check=check['id'], mutation=mutation, exit=p.returncode,
                            stdout=p.stdout, stderr=p.stderr))
        print(check['id'], mutation, p.returncode, flush=True)
        assert p.returncode == (0 if mutation == 'baseline' else 3), (mutation, p.stdout, p.stderr)
    for name in ['loop_g4_live_20261108i_prefix26', 'loop_g4_live_20261108i_partial20616']:
        c = next(c for c in checks if c['id'] == name)
        args = [c['corpus'], *c['args']]
        run(c, 'baseline', args)
        if 'prefix26' in name:
            import struct
            b = bytearray((ROOT/args[0]).read_bytes())
            assert struct.unpack_from('<I', b, 48+0xFF324)[0] == 111
            struct.pack_into('<I', b, 48+0xFF324, 110)
            dst = ROOT/'build/g2-confluence-support110.bin'
            dst.write_bytes(b)
            changed = args.copy()
            changed[0] = str(dst)
            changed[8] = changed[8].replace('.loop-refresh-v111.json', '.loop-refresh.json')
            run(c, 'support110', changed)
        if 'partial' in name:
            for kind, argidx, offset in [('rng_extended', 2, 4+20610*20+12),
                                         ('physical_last_entry', 5, 8+52*496+240),
                                         ('boundary', 0, 44)]:
                b = bytearray((ROOT/args[argidx]).read_bytes())
                b[offset] ^= 1
                dst = ROOT/('build/g2-confluence-'+kind+'.bin')
                dst.write_bytes(b)
                changed = args.copy()
                changed[argidx] = str(dst)
                run(c, kind, changed)
        else:
            d = json.loads((ROOT/args[4]).read_text())
            assert d['calendar_unknown']
            d['calendar_unknown'] = False
            dst = ROOT/'build/g2-confluence-known-empty.json'
            dst.write_text(json.dumps(d))
            changed = args.copy()
            changed[4] = str(dst)
            run(c, 'known_empty_calendar', changed)
    paths = [checker, ROOT/'tools/check_loop_prefix/main.odin', Path(__file__)]
    report = dict(sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},
                  results=results, scope='Actual saved confluence window baselines, unknown-calendar requirement, legacy support boundary and mutations beyond the prior 25-root window. Source artifacts preserved.')
    (ROOT/'research/experiments/g4-live-20261108i-context-confluence-mutations.json').write_text(json.dumps(report, indent=2)+'\n')


if __name__ == '__main__':
    main()
