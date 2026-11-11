#!/usr/bin/env python3
"""Original 00945333/00945487 with the 006BD840 comparator against the Odin sort."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

ODIN='/opt/homebrew/bin/odin'

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    native=ROOT/'build/player-list-sort-original.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/player_list_sort.c','-o',str(native)])
    checker=ROOT/'build/check-player-list-sort'
    run([ODIN,'build','tools/check_player_list_sort','-o:speed','-out:'+str(checker)])
    win=lambda p:'Z:'+str(p).replace('/','\\')
    files=[ROOT/f'build/player-list-sort-{suffix}.bin' for suffix in ('original','repeat')]
    for path in files:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
    assert files[0].read_bytes()==files[1].read_bytes(),'repeat differs'
    output,_=run([str(checker),str(files[0])])
    assert 'player_list_sort=true mismatches=0' in output,output
    bad=ROOT/'build/player-list-sort-mutated.bin'
    raw=bytearray(files[0].read_bytes());raw[12+660]^=1;bad.write_bytes(raw)
    rejected=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True)
    assert rejected.returncode==3 and 'mismatch' in rejected.stderr,rejected.stderr
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
        original_functions=['00945333','00945487','009454D5','006BD840','00945640'],
        precision=[24,53,64],cases=12288,
        scope=('Private PE execution with the image mapped at its declared 0x400000 base; '
               'the original sort and comparator run on a synthetic 64 KiB match arena. '
               'Covers equal weights, carrier, 0x91DE priority, 2..40 entries and all three '
               'x87 precisions. Does not attach to the game or feed native results to production.'),
        corpus=str(files[0].relative_to(ROOT)),corpus_sha256=digest(files[0]),
        repeat_identical=True,single_bit_mutation_detected=True,
        sources_sha256={p:digest(ROOT/p) for p in ['tools/penalty_oracle/player_list_sort.c',
            'tools/penalty_oracle/run_player_list_sort.py','tools/check_player_list_sort/main.odin',
            'src/sim/match/player_list.odin']},
        oracle_sha256=digest(native),checker_sha256=digest(checker),stdout=output.strip())
    out=ROOT/'research/experiments/player-list-sort-2026-11-11.json'
    out.write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())

if __name__=='__main__':main()
