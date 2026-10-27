#!/usr/bin/env python3
"""Exercise armed cancellation and verify restored instructions in an idle copy.

Run only when the isolated game's GUI is on the results screen. This deliberately
captures no match entry; it checks cleanup, not port/original equality.
"""
import json
import subprocess
import time
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT, WINE, digest, run


def main():
    wine = [WINE,'--bottle','cm-analysis','--no-update','--no-gui']
    probe = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe,'cm-analysis')
    prefix = ROOT/'build/loop-entry-cancel-check'
    arm, trace = prefix.with_suffix('.arm'), prefix.with_suffix('.jsonl')
    cancel = ROOT/'build/loop-entry-cancel-check.jsonl.cancel'
    assert not any(p.exists() for p in [arm,trace,cancel])
    win = lambda p:'Z:'+str(p).replace('/','\\')
    process = subprocess.Popen(wine+[str(ROOT/'build/trace-loop-entry.exe'),'--attach',
        str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),
        'confirmed-isolated-copy','0x7103e0'])
    def wait(event):
        start = time.monotonic()
        while not trace.exists() or event not in trace.read_text():
            assert process.poll() is None
            assert time.monotonic()-start < 30
            time.sleep(.05)
    try:
        wait('started');arm.touch();wait('armed');cancel.touch()
        assert process.wait(timeout=30) == 27
    finally:
        if process.poll() is None:
            cancel.touch();process.wait(timeout=30)
    events = [json.loads(line) for line in trace.read_text().splitlines()]
    assert events[-1] == dict(event='finished',error=27,draws=0)
    restored = Reader(wine,probe['pid']).read([('root',0x6b98c0,1),('offball',0x7103e0,1),('rng',0x90cfc0,1)])
    assert [r['hex'] for r in restored] == ['81','83','51']
    names = ['tools/runtime_probe/trace_loop_entry.c','tools/runtime_probe/run_loop_entry_capture.py','tools/runtime_probe/check_loop_cancel.py']
    report = dict(events=events,restored=restored,restored_instructions=3,entry_captured=False,
        sources_sha256={name:digest(ROOT/name) for name in names},
        limitation='Armed cancellation on the isolated results screen; no entry or simulation equality tested.')
    (ROOT/'research/experiments/loop-entry-cancel-check.json').write_text(json.dumps(report,indent=2)+'\n')
    print('armed cancellation: exit=27; detached; restored=3/3; no match sample')


if __name__ == '__main__':
    main()
