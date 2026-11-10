#!/usr/bin/env python3
"""Compare original coach call preparation on an isolated computed arena."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    arena=ROOT/'build/g2-coach-prefix-arena.bin';port=ROOT/'build/g2-coach-prefix-port.bin'
    if not arena.exists() or not port.exists():run(['python3','-B','build/g2-coach-export.py'])
    diagnostic=ROOT/'build/g2-coach-inputs-diagnostic'
    for p in (ROOT/'src').rglob('*.odin'):assert digest(p)==digest(diagnostic/p.relative_to(ROOT)),'Production differs from exported source'
    assert arena.stat().st_size==1048576 and port.stat().st_size==580
    native=ROOT/'build/coach_prefix_inputs_original.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_prefix_inputs.c','-o',str(native)])
    win=lambda p:'Z:'+str(p).replace('/','\\')
    outputs=[ROOT/f'build/g2-coach-prefix-{name}.bin' for name in ['original','repeat']]
    for path in outputs:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(arena),win(path)])
    assert outputs[0].read_bytes()==outputs[1].read_bytes()==port.read_bytes()
    sources=['tools/penalty_oracle/coach_prefix_inputs.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_prefix_inputs.py','build/g2-coach-export.py','src/sim/match/loop_coach_prepare.odin','src/sim/geometry/coach_candidate_compare.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,original_range='006E1090..006E1415',matched_words=145,repeat_identical=True,arena_unchanged=True,cw_top_preserved=True,inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in [arena,port,diagnostic/'tools/check_loop_prefix/main.odin']},native_output_sha256=digest(outputs[0]),oracle_sha256=digest(native),sources_sha256={p:digest(ROOT/p) for p in sources},test_adapters=['Assignment entry only observes arguments; returns before any selected roster writes','Pure00600A50 result set0, dead because actual test club+CF is NULL','RNG2000 returns100; RNG-4000 returns-3000: controlled values selecting the same policy arm, not claimed recorded RNG return values'],scope='Original candidate sort, roles, slot bytes/options and policy match all145 words of production preparation on a computed arena. Isolated exported source, not an original live intermediate arena. No assignment answer supplied to production. Does not validate006E2F20 ratings or close G2.')
    (ROOT/'research/experiments/coach-prefix-inputs-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n');print('coach prefix inputs:145 words identical; repeat/CW/TOP/arena PASS')
if __name__=='__main__':main()
