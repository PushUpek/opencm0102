#!/usr/bin/env python3
"""Validate the original dispatcher's six outgoing shot arguments."""
import json
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/g2_shot_caller_abi.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_caller_abi.c', '-o', str(exe)])
    command = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
               'Z:'+str(ROOT/'game/cm0102.exe').replace('/', '\\')]
    first, _ = run(command);second, _ = run(command)
    assert first == second
    result = json.loads(first)
    assert result['cases'] == 8 and result['mismatches'] == 0 and result['arguments'] == 6
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_caller_abi.c', 'tools/penalty_oracle/run_shot_caller_abi.py',
               'tools/penalty_oracle/main.c', 'src/sim/match/loop_dispatch_direct.odin',
               'src/sim/match/loop_shot_after_contest.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET, result=result,
                  repeat_identical=True, oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Real dispatcher push instructions and original empty pending-slot selector. The final shot callee is an ABI observer, not an execution of shot behavior. Checks full argument words, frame+78 pointee and stack restoration.')
    (ROOT/'research/experiments/shot-caller-abi-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(first.strip())


if __name__ == '__main__':
    main()
