#!/usr/bin/env python3
"""Compare score alternatives and their complete native direction effects."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe=ROOT/'build/direction_apply_confluence_original.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/action_direction_apply.c','-o',str(exe)])
    win=lambda p:'Z:'+str(p).replace('/','\\')
    base=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe')]
    outputs=[]
    for profile in [0,1]:
        path=ROOT/f'build/direction-apply-confluence-{profile}-original.bin'
        repeat=ROOT/f'build/direction-apply-confluence-{profile}-repeat.bin'
        for out in [path,repeat]:run(base+[win(out),'0',str(profile)])
        assert path.read_bytes()==repeat.read_bytes()
        outputs.append(path)
    standard=ROOT/'build/direction-apply-standard-repeat.bin'
    run(base+[win(standard),'0'])
    assert standard.read_bytes()==(ROOT/'build/action-direction-apply-original.bin').read_bytes()
    checker=ROOT/'build/g2-direction-confluence-checker'
    run(['/opt/homebrew/bin/odin','build','tools/check_action_direction_apply','-o:speed','-out:'+str(checker)])
    first,_=run([str(checker),str(outputs[0]),'build/random-table.bin',str(outputs[1])])
    second,_=run([str(checker),str(outputs[1]),'build/random-table.bin'])
    raw=bytearray(outputs[1].read_bytes());raw[12+18*4]^=1
    bad=ROOT/'build/direction-apply-confluence-mutated.bin';bad.write_bytes(raw)
    mutation=subprocess.run([str(checker),str(bad),'build/random-table.bin'],cwd=ROOT,capture_output=True,text=True)
    assert mutation.returncode==3
    deferred=ROOT/'build/g2-direction-deferred-checker'
    run(['/opt/homebrew/bin/odin','build','tools/check_action_direction_complete','-o:speed','-out:'+str(deferred)])
    complete,_=run([str(deferred),'build/action-direction-complete-original.bin','build/random-table.bin'])
    assert 'deferred_scores=' in complete
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    sources=['src/sim/geometry/action_direction_apply.odin','src/sim/geometry/action_direction_complete.odin',
             'src/sim/match/loop_carrier_contest.odin','src/sim/match/loop_carrier_apply.odin',
             'src/sim/match/loop_carrier_event_phase.odin','src/sim/match/state.odin',
             'src/sim/match/loop_restart_prefix.odin','src/sim/match/loop_dribble_foul_tail.odin',
             'tools/runtime_probe/prepare_loop_entry_replay.py',
             'tools/check_action_direction_apply/main.odin','tools/check_action_direction_complete/main.odin',
             'tools/penalty_oracle/action_direction_apply.c','tools/penalty_oracle/action_direction_prefix.c',
             'tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c',
             'tools/penalty_oracle/run_direction_apply_confluence.py']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                native_cases_per_profile=24576,native_cases=49152,deferred_direction_cases=98304,
                repeat_identical=True,default_corpus_unchanged=True,native_abi_cw_top_and_footprint_preserved=True,
                stdout=first,other_stdout=second,deferred_stdout=complete,
                mutation=dict(exit=mutation.returncode,stderr=mutation.stderr),
                inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in outputs+[ROOT/'build/action-direction-complete-original.bin',ROOT/'build/random-table.bin']},
                sources_sha256={p:digest(ROOT/p) for p in sources},
                scope='Both native score alternatives, full player records, counters, flag, float and ordered RNG. Separate native direction rows verify deferred score sets. Missing human context is never assigned a concrete value. This is controlled native evidence, not another completed live root.')
    (ROOT/'research/experiments/direction-apply-confluence-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(first+second+complete)


if __name__=='__main__':main()
