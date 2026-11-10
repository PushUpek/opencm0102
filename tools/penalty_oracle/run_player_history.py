#!/usr/bin/env python3
"""Compare regular player-history queries against all three original helpers."""
import json
import subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    native=ROOT/'build/player_history_original.exe'
    checker=ROOT/'build/g2-check-player-history'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/player_history.c','-o',str(native)])
    run(['/opt/homebrew/bin/odin','build','tools/check_player_history','-o:speed','-out:'+str(checker)])
    files=[ROOT/f'build/g2-player-history-{name}.bin' for name in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for path in files:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
    assert files[0].read_bytes()==files[1].read_bytes()
    output,_=run([str(checker),str(files[0])])
    assert output=='cases=196608 player_history=true exact80=true mismatches=0'
    raw=bytearray(files[0].read_bytes());raw[12+60]^=1
    bad=ROOT/'build/g2-player-history-mutated.bin';bad.write_bytes(raw)
    rejected=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True)
    assert rejected.returncode==3 and 'mismatch' in rejected.stderr
    sources=['tools/penalty_oracle/player_history.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_player_history.py','tools/check_player_history/main.odin','src/sim/records/player_history.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                original_functions=['007C1E30','007C3920','007C2150'],cases=196608,precisions=[24,53,64],
                mismatches=0,repeat_identical=True,single_bit_mutation_detected=True,
                control_word_and_top_preserved=True,checker_stdout=output,
                corpus_sha256=digest(files[0]),oracle_sha256=digest(native),
                checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p) for p in sources},
                exact80_results=True,memory_adapters=['player-count global rebased','13 immutable constant operands rebased','2 jump-table operands and28 entries rebased','raw test manager and39-byte index rows with32-byte history records'],
                scope='Whole normal-kind path of007C1E30 with real007C3920 and007C2150. Kinds1..6 and fields1..22 except19. Covers absent rows, out-of-range player index, signed words/dword, zero/small/full appearance counts, fallback18/20 and exact80-bit x87 results at PC24/53/64. Composite kinds100..102,field19 and error-dialog paths remain unsupported. No supplied native history answers in production and no extra G2 roots.')
    (ROOT/'research/experiments/player-history-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output,flush=True)

if __name__=='__main__':main()
