#!/usr/bin/env python3
"""Types77..80, null club/nation, original table-backed RNG without refill."""
import json, struct, subprocess
from collections import Counter
from run import ROOT, TARGET, CC, WINE, ODIN, digest, run
from audit_notify_reactions import main as audit

PREFIX = 204012
ROW = 1230


def main():
    audit()
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/notify_reaction.c', '-o', 'build/notify_reaction_oracle.exe'])
    paths = [ROOT / 'build' / f'notify-reaction-{s}.bin' for s in ['original', 'repeat']]
    win = lambda p: 'Z:' + str(p).replace('/', '\\')
    for path in paths:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
             'build/notify_reaction_oracle.exe', win(ROOT/'game/cm0102.exe'), win(path)])
    raw = paths[0].read_bytes()
    assert raw == paths[1].read_bytes() and len(raw) == PREFIX + 3072*ROW
    # Verify that the checker receives the original EXE RNG table, not a generated stream.
    pe = (ROOT/'game/cm0102.exe').read_bytes()
    nt = struct.unpack_from('<I', pe, 60)[0]
    sh = nt+24+struct.unpack_from('<H', pe, nt+20)[0]
    for j in range(struct.unpack_from('<H', pe, nt+6)[0]):
        va, size, offset = struct.unpack_from('<III', pe, sh+j*40+12)
        if va <= 0x6a2454 < va+size:
            start = offset+0x6a2454-va
            assert raw[12:PREFIX] == pe[start:start+204000]
            break
    else:
        raise AssertionError('RNG section')
    run([ODIN, 'build', 'tools/check_notify_reaction', '-o:none', '-out:build/check_notify_reaction'])
    checker = ROOT/'build/check_notify_reaction'
    output, _ = run([str(checker), str(paths[0])])
    counts, draw4, first_draws = Counter(), set(), set()
    tests = []
    for k in range(3072):
        row = raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW]
        first, kind, ident = struct.unpack_from('<III', row, 4)
        reaction, effect = struct.unpack_from('<ii', row, 169)
        n = struct.unpack_from('<I', row, 64)[0]
        counts[f'kind_{kind}'] += 1
        counts[f'first_{first}'] += 1
        counts[f'reaction_{reaction}'] += 1
        counts[f'effect_{effect}'] += 1
        counts['draws'] += n
        first_draws.add(struct.unpack_from('<i', row, 76)[0])
        if n == 3:
            draw4.add(struct.unpack_from('<i', row, 116)[0])
            counts['byte_add_wrap'] += row[350+ident*31+19] < struct.unpack_from('<I', row, 32)[0]
        if k % 192 == 0 or reaction == 3:
            tests.extend((f'case{k}_field{off}', k, off) for off in
                         [52, 56, 60, 64, 68, 72, 76, 80, 84, 169, 173,
                          350+ident*31+18, 350+ident*31+19, 350+248+ident*79+12])
    assert draw4 == {0, 1, 2, 3} and counts['byte_add_wrap'] > 0
    assert {0,1,4,5,29499,29500,29999,30000,31999} <= first_draws
    assert all(counts[f'effect_{e}'] for e in [-1, 0, 1])
    tests.extend((f'payload_byte{j}', 0, 128+j) for j in range(222))
    tests.extend((f'trace_extra_field{off}', next(k for k in range(3072)
                 if struct.unpack_from('<I', raw, PREFIX+k*ROW+64)[0] == 3), off)
                 for off in range(88, 128, 4))
    bad = ROOT/'build/notify-reaction-mutated.bin'
    for name, k, offset in tests:
        mutated = bytearray(raw)
        mutated[PREFIX+k*ROW+offset] ^= 1
        bad.write_bytes(mutated)
        result = subprocess.run([str(checker), str(bad)], capture_output=True, text=True)
        assert result.returncode == 3, (name, result.stdout, result.stderr)
    sources = ['src/sim/records/notify_reaction.odin', 'src/sim/records/notify_message.odin',
               'src/sim/random/stream.odin', 'src/sim/random/traced.odin',
               'src/sim/numeric/dyadic.odin',
               'tools/check_notify_reaction/main.odin', 'tools/penalty_oracle/notify_reaction.c',
               'tools/penalty_oracle/notify_message_relocations.inc',
               'tools/penalty_oracle/run_notify_reaction.py', 'tools/penalty_oracle/main.c',
               'tools/penalty_oracle/run.py', 'tools/penalty_oracle/audit_notify_reactions.py',
               'tools/penalty_oracle/run_notify_message.py', 'research/functions/notify-message-static.json']
    report = dict(target_sha256=TARGET, cases=3072, mismatches=0, repeat_identical=True,
                  observer_matches_unobserved_original=True, original_rng_table_verified=True,
                  counts=dict(counts), rng4_results=sorted(draw4), first_draws=sorted(first_draws),
                  mutations_detected=len(tests), checker_output=output,
                  original_constructor_setters_rng=True, abi_x87_seh_source_names_guards=True,
                  corpus_sha256=digest(paths[0]), sources_sha256={s:digest(ROOT/s) for s in sources},
                  limitations=['Types77..80 only; null source club and nation; forced route lowbyte1.',
                               'RNG cursor remains inside original table, no refill/clock/CRT draws.',
                               'Dispatcher is a capture boundary; no queue insertion or expiry integration.',
                               'Manager relation helpers and type81 remain open.'])
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    (ROOT/'research/experiments/notify-reaction-result.json').write_text(json.dumps(report, indent=2)+'\n')
    paths[1].unlink();bad.unlink()
    print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}, indent=2))


if __name__ == '__main__':
    main()
