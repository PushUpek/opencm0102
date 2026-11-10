#!/usr/bin/env python3
"""Validate the match event adapter against real x86 post-risk loop execution."""
import json
import re
import struct
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    checker = ROOT/'build/g2-check-loop-events'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_action_loop_events', '-o:speed',
         '-out:'+str(checker), '-extra-linker-flags:-Wl,-stack_size,0x4000000'])
    profiles = {}
    for profile, flags in [('standard', []), ('actions', ['-DCM_LOOP_EVENT_ACTION_COMMANDS'])]:
        exe = ROOT/'build'/('g2_loop_events_'+profile+'.exe')
        run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
             '-Wno-misleading-indentation', *flags, '-Wl,--image-base,0x10000000',
             'tools/penalty_oracle/action_loop_events.c', '-o', str(exe)])
        stem = ROOT/'build'/('g2-loop-events-'+profile)
        original = stem.with_suffix('.bin')
        repeat = stem.with_suffix('.repeat.bin')
        for output in [original, repeat]:
            run(wine+[str(exe), win(ROOT/'game/cm0102.exe'), win(output)])
        assert original.read_bytes() == repeat.read_bytes()
        raw = original.read_bytes()
        assert struct.unpack_from('<4I', raw) == (0x31454c41, 12288, 3816, int(profile=='actions'))
        output, _ = run([str(checker), str(original), str(ROOT/'build/random-table.bin')])
        match = re.search(r'engine_cases=(\d+) engine_events=(\d+) mismatches=0', output)
        assert match and int(match[1]) == 2208 and int(match[2]) > 0
        mutation = bytearray(raw)
        case = next(k for k in range(12288) if struct.unpack_from('<I', raw, 16+k*3816+40)[0]
                    and not struct.unpack_from('<I', raw, 16+k*3816+44)[0])
        mutation[16+case*3816+1004+0x4d] ^= 1
        bad = stem.with_suffix('.mutated.bin')
        bad.write_bytes(mutation)
        detected = subprocess.run([str(checker), str(bad), str(ROOT/'build/random-table.bin')],
                                  cwd=ROOT, capture_output=True, text=True)
        assert detected.returncode == 3 and 'engine player writes' in detected.stderr
        profiles[profile] = dict(cases=12288, engine_cases=int(match[1]), engine_events=int(match[2]),
                                 stdout=output, repeat_identical=True, player_mutation_detected=True,
                                 mutation_case=case, mutation_stderr=detected.stderr,
                                 corpus=str(original.relative_to(ROOT)), corpus_sha256=digest(original),
                                 oracle_sha256=digest(exe))
        print(profile, output.strip(), flush=True)
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    low_checker = ROOT/'build/g2-check-low-event'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_action_event', '-o:speed',
         '-out:'+str(low_checker), '-extra-linker-flags:-Wl,-stack_size,0x4000000'])
    low_corpus = ROOT/'build/action-event-original.bin'
    low_stdout, _ = run([str(low_checker), str(low_corpus), str(ROOT/'build/random-table.bin')])
    assert 'low_engine_calls=24 mismatches=0' in low_stdout
    low_bad = ROOT/'build/g2-low-event-adapter-mutated.bin'
    low_raw = bytearray(low_corpus.read_bytes());low_raw[12+534+0x4d] ^= 1;low_bad.write_bytes(low_raw)
    rejected = subprocess.run([str(low_checker), str(low_bad), str(ROOT/'build/random-table.bin')],
                              cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'low engine player' in rejected.stderr
    low = dict(cases=24576, engine_calls=24, stdout=low_stdout, corpus=str(low_corpus.relative_to(ROOT)),
               corpus_sha256=digest(low_corpus), player_mutation_detected=True,
               mutation_stderr=rejected.stderr)
    print(low_stdout.strip(), flush=True)
    sources = ['src/sim/match/loop_action_events.odin', 'src/sim/match/loop_action_selector.odin',
               'src/sim/match/loop_dribble.odin', 'src/sim/match/loop_receive_risk.odin',
               'src/sim/match/loop_recovery.odin', 'src/sim/geometry/action_loop_events.odin',
               'src/sim/geometry/action_event.odin', 'src/sim/records/event_registry.odin',
               'tools/penalty_oracle/action_loop_events.c', 'tools/penalty_oracle/action_loop_events_relocations.inc',
               'tools/penalty_oracle/action_severity.c', 'tools/penalty_oracle/event_registration.inc',
               'tools/penalty_oracle/main.c', 'tools/penalty_oracle/run_loop_event_integration.py',
               'tools/check_action_loop_events/main.odin', 'tools/check_action_loop_events/engine.odin',
               'tools/check_action_event/main.odin', 'tools/check_action_event/engine.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET, profiles=profiles,low_energy=low,
                  sources_sha256={name: digest(ROOT/name) for name in sources},
                  scope='Real original post-risk loop, events and owned registry. The match adapter is compared on 2208 single-source cases in each profile; the actions profile uses commands 16/108. These are controlled private cases, not additional live roots or G2 acceptance.')
    (ROOT/'research/experiments/loop-event-integration-2026-11-08.json').write_text(json.dumps(report, indent=2)+'\n')


if __name__ == '__main__':
    main()
