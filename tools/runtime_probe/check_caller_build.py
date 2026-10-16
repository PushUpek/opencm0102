#!/usr/bin/env python3
"""Verify that the optional live mode leaves the synthetic build unchanged."""
import hashlib
import json
from run import ROOT, CC, digest, run

BASELINE = '548ef6bc2819187644f5ee7b7328fac1450483f9'


def main():
    baseline = ROOT / 'build/caller-baseline.c'
    baseline.write_text(run(['git', 'show', BASELINE + ':tools/penalty_oracle/refresh_caller.c']))
    objects = []
    for name, source in [('baseline', str(baseline)), ('current', 'tools/penalty_oracle/refresh_caller.c')]:
        output = ROOT / f'build/caller-{name}.o'
        run([CC, '-O2', '-I', 'tools/penalty_oracle', '-c', source, '-o', str(output)])
        objects.append(output)
    sections = {}
    for section in ('.text', '.text.startup', '.data', '.rdata', '.rdata$zzz'):
        values = []
        for name, obj in zip(('baseline', 'current'), objects):
            output = ROOT / f'build/caller-{name}-{section[1:]}.bin'
            run(['/opt/homebrew/bin/i686-w64-mingw32-objcopy', '-O', 'binary', '--only-section=' + section,
                 str(obj), str(output)])
            values.append(output.read_bytes())
        assert values[0] == values[1], section
        sections[section] = {'bytes': len(values[0]), 'sha256': hashlib.sha256(values[0]).hexdigest()}
    def relocations(obj):
        text = run(['/opt/homebrew/bin/i686-w64-mingw32-objdump', '-r', str(obj)])
        return '\n'.join(line for line in text.splitlines() if line.strip() and 'file format' not in line)
    assert relocations(objects[0]) == relocations(objects[1])
    paths = ['tools/runtime_probe/check_caller_build.py', 'tools/runtime_probe/run.py',
             'tools/penalty_oracle/refresh_caller.c', 'tools/penalty_oracle/main.c',
             'tools/penalty_oracle/human_control_fixture.h', 'tools/penalty_oracle/saved_prefix_fixture.h',
             'tools/penalty_oracle/club_alias_fixture.h']
    report = {'baseline_commit': BASELINE, 'baseline_source_sha256': digest(baseline),
              'synthetic_sections_identical': sections, 'relocations_identical': True,
              'sources_sha256': {p: digest(ROOT / p) for p in paths},
              'limitations': ['Default build only; optional CM_LIVE_REPLAY mode verified by its differential replay',
                              'Object sections/relocations compared, not a new run of the full synthetic corpus']}
    (ROOT / 'research/experiments/refresh-caller-build-isolation.json').write_text(json.dumps(report, indent=2) + '\n')
    print('synthetic sections=5 identical; relocations identical')


if __name__ == '__main__':
    main()
