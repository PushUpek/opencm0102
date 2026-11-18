#!/usr/bin/env python3
"""Compare tiny reserve inputs against the actual x86 coach-condition fragment."""
import json, struct, subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    native=ROOT/'build/coach_condition_tiny_original.exe'
    checker=ROOT/'build/check-coach-condition-tiny'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_condition_tiny.c','-o',str(native)])
    run(['/opt/homebrew/bin/odin','build','tools/check_coach_condition_score','-o:speed','-out:'+str(checker)])
    win=lambda p:'Z:'+str(p).replace('/','\\')
    files=[ROOT/('build/coach-condition-tiny-'+s+'.bin') for s in ['original','repeat']]
    for path in files:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
    assert files[0].read_bytes()==files[1].read_bytes()
    output,_=run([str(checker),str(files[0])])
    assert output=='cases=196608 coach_condition_score=true mismatches=0'
    raw=files[0].read_bytes(); assert struct.unpack_from('<3I',raw)==(0x31435343,196608,80)
    reserves={struct.unpack_from('<I',raw,12+j*80+28)[0]for j in range(196608)}
    assert {0,0x80000000,1,0x80000001,0x7fffff,0x800000,0x2ba00000,0xaba00000}<=reserves
    mutations=[]
    for offset in [64,68,72,76]:
        data=bytearray(raw);data[12+offset]^=1;path=ROOT/'build/coach-condition-tiny-mutated.bin';path.write_bytes(data)
        r=subprocess.run([str(checker),str(path)],cwd=ROOT,capture_output=True,text=True)
        assert r.returncode==3 and 'mismatch' in r.stderr
        mutations.append(offset)
    paths=['tools/penalty_oracle/coach_condition_tiny.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_condition_tiny.py','tools/check_coach_condition_score/main.odin']
    paths += [str(p.relative_to(ROOT))for folder in ['records','numeric']for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=196608,precisions=[24,53,64],mismatches=0,repeat_identical=True,mutated_result_offsets_detected=mutations,control_word_and_top_preserved=True,distinct_reserve_bits=len(reserves),checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(native),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},scope='Actual006E50AD..006E5232 and0062C3D0. Raw signed binary32 normal/subnormal/zero reserve, including live17a field59=2BA00000, original energy/period/recovery/options/terminal paths. Initial condition is a component register input. Exact reserve decoding is scoped to coach-condition; generic shot decoder unchanged. No native rating or branch supplied to the match replay. No extra completed G2 roots implied by this component test.')
    (ROOT/'research/experiments/coach-condition-tiny-2026-11-18.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output+'; repeat/CW/TOP/4 mutations PASS',flush=True)


if __name__=='__main__':main()
