#!/usr/bin/env python3
"""Prepare original selector cases and verify its bounded input/output contract before an Odin port."""
import json
import struct
from collections import Counter
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, digest, run

SCENARIOS = ['no rival', 'rival at target', 'equal distance', 'farther rival',
             'inactive rival', 'busy rival', 'self only', 'role 1 tie', 'role 2 tie',
             'last entry rival', 'rival slot 11', 'other side rival']


def expected(scenario, sx, sy, tx, ty, table):
    subject = table[abs(sy-ty)*9+abs(sx-tx)]
    role = 1 if scenario in (7, 10) else 2 if scenario == 8 else 0
    if subject == 0 and role != 1:
        return 1
    if scenario in (0, 4, 5, 6, 11):
        return 1
    ox, oy = tx, ty
    if scenario in (2, 7, 8):
        ox, oy = sx, sy
    if scenario == 3:
        ox, oy = (8 if tx < 4 else 0), (11 if ty < 6 else 0)
    other = table[abs(oy-ty)*9+abs(ox-tx)]
    return int(not (other < subject or (role == 1 and other == subject)))


def main():
    original = ROOT/'game/cm0102.exe'
    assert digest(original) == TARGET
    run([CC, '-O2', '-Wl,--image-base,0x10000000', 'tools/penalty_oracle/nearest_candidate.c',
         '-o', 'build/nearest_candidate_oracle.exe'])
    output = ROOT/'build/nearest-candidate-original.bin'
    command = [WINE,'--bottle','cm-analysis','--no-update','--no-gui',
               str(ROOT/'build/nearest_candidate_oracle.exe'),str(original)]
    _, log = run(command+['Z:'+str(output).replace('/','\\')])
    size = 3*2*12*108*108
    assert f'selector original cases={size}' in log
    repeat = ROOT/'build/nearest-candidate-repeat.bin'
    run(command+['Z:'+str(repeat).replace('/','\\')])
    assert output.read_bytes() == repeat.read_bytes()
    bits = json.loads((ROOT/'research/structures/pitch-distance-table.json').read_text())['float32_bits']
    table = [struct.unpack('<f',struct.pack('<I',int(b,16)))[0] for b in bits]
    raw, index, histogram, errors = output.read_bytes(), 0, Counter(), []
    assert len(raw) == size
    for mode in (24,53,64):
        for side in (0,1):
            for scenario in range(12):
                for sy in range(12):
                    for sx in range(9):
                        for ty in range(12):
                            for tx in range(9):
                                wanted=expected(scenario,sx,sy,tx,ty,table)
                                if raw[index]!=wanted:
                                    errors.append(dict(index=index,mode=mode,side=side,scenario=scenario,
                                                       source=[sx,sy],target=[tx,ty],original=raw[index],contract=wanted))
                                histogram[f'{scenario}:{raw[index]}']+=1;index+=1
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                original_function='0x006C3010',dependency_functions=['0x00714D30','0x006F09B0','0x00717410','0x006C38C0'],
                cases=size,coordinate_pairs=11664,sides=[0,1],precision=[24,53,64],
                scenarios=SCENARIOS,contract_mismatches=len(errors),first_mismatches=errors[:20],
                output_sha256=digest(output),repeat_identical=True,histogram=dict(histogram),
                no_match_state_writes=True,
                output_order=['precision 24/53/64','side 0/1','scenario 0..11','source y/x','target y/x'],
                sources_sha256={p:digest(ROOT/p) for p in ['tools/penalty_oracle/nearest_candidate.c',
                    'tools/penalty_oracle/run_nearest_candidate.py','tools/penalty_oracle/main.c',
                    'research/functions/nearest-candidate-static.json','research/structures/pitch-distance-table.json']},
                limitations=['Original private PE only; production Odin selector has not been implemented',
                    'Synthetic bounded geometry and eligibility fixtures, not a live action trace',
                    'Two absolute constant/table operands relocated; internal relative calls remain original',
                    'Shared PE loader also patches an unused penalty fragment in private memory',
                    'Scenario slot 11 checks the nonnegative eligibility predicate; normal tactical slots are 0..10',
                    'Return compared as AL; upper EAX bits are unspecified'])
    (ROOT/'research/experiments/nearest-candidate-original-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f'original cases={size} contract_mismatches={len(errors)} repeat_identical=true')
    assert not errors, errors[:3]
    assert digest(original) == TARGET


if __name__=='__main__':main()
