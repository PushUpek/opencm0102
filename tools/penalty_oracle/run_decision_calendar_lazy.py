#!/usr/bin/env python3
"""Check missing-calendar decisions against both original calendar alternatives."""
import hashlib
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/decision_calendar_lazy_original.exe'
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', 'tools/penalty_oracle/decision_eligibility.c', '-o', str(exe)])
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    base = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe), win(ROOT/'game/cm0102.exe')]
    paths = {}
    counts = {}
    for profile in ['clear', 'blocked']:
        output = ROOT/f'build/decision-calendar-{profile}-original.bin'
        repeat = ROOT/f'build/decision-calendar-{profile}-repeat.bin'
        _, stderr = run(base+[win(output), 'observed', profile])
        run(base+[win(repeat), 'observed', profile])
        assert output.read_bytes() == repeat.read_bytes()
        paths[profile] = output
        counts[profile] = stderr.strip()
    baseline = ROOT/'build/decision-calendar-standard-repeat.bin'
    run(base+[win(baseline)])
    assert baseline.read_bytes() == (ROOT/'build/decision-eligibility-original.bin').read_bytes()
    checker = ROOT/'build/check-decision-calendar-lazy'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_decision_eligibility', '-o:speed', '-out:'+str(checker)])
    stdout, _ = run([str(checker), str(paths['clear']), str(paths['blocked'])])
    assert 'calendar_lazy_cases=32768' in stdout and 'mismatches=0' in stdout
    mutations = {}
    for profile, offset in [('clear', 926), ('blocked', 926)]:
        raw = bytearray(paths[profile].read_bytes())
        for k in range(32768): raw[12+k*930+offset] ^= 1
        bad = ROOT/f'build/decision-calendar-{profile}-mutated.bin';bad.write_bytes(raw)
        command = [str(checker), str(bad if profile=='clear' else paths['clear']), str(bad if profile=='blocked' else paths['blocked'])]
        result = subprocess.run(command, capture_output=True, text=True, cwd=ROOT)
        assert result.returncode == 3
        mutations[profile] = dict(exit=result.returncode, stderr=result.stderr[:1000])
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['src/sim/records/decision_eligibility.odin', 'src/sim/match/loop_dispatch.odin',
               'src/sim/match/loop_dispatch_post_keeper.odin', 'tools/check_decision_eligibility/main.odin',
               'tools/check_decision_eligibility/calendar_lazy.odin', 'tools/penalty_oracle/decision_eligibility.c',
               'tools/penalty_oracle/external_lookup_relocations.inc', 'tools/penalty_oracle/main.c',
               'tools/penalty_oracle/run_decision_calendar_lazy.py', 'tools/runtime_probe/prepare_loop_entry_replay.py']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  native_cases_per_profile=32768, profiles=['clear', 'blocked'], repeat_identical=True,
                  original_profile_unchanged=True, native_state_preserved=True,
                  stdout=stdout, helper_counts=counts, mutations=mutations,
                  corpus_sha256={p:digest(f) for p,f in paths.items()},
                  sources_sha256={p:digest(ROOT/p) for p in sources},
                  scope='Original eligibility and fixture-gate with both concrete calendar predicates. Unknown calendar is explicit. Only a valid leaf/index with identical final outcomes can resolve; known-empty tables, invalid indices and parent traversal remain rejected. No synthesized calendar values or full-match acceptance.')
    (ROOT/'research/experiments/decision-calendar-lazy-2026-11-08.json').write_text(json.dumps(report, indent=2)+'\n')
    print(stdout.strip())


if __name__ == '__main__':
    main()
