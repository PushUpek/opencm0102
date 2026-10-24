#!/usr/bin/env python3
"""Independent native admission arithmetic + actual PRNG, not full selector."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    factor=ROOT/'build/action-target-factor-original.bin'
    prior=json.loads((ROOT/'research/experiments/action-target-factor-result.json').read_text())
    assert digest(factor)==prior['corpus_sha256']
    run([CC,*FLAGS,'tools/penalty_oracle/action_target_gate.c','-o','build/action_target_gate_oracle.exe'])
    paths=[ROOT/f'build/action-target-gate-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_gate_oracle.exe',win(ROOT/'game/cm0102.exe'),win(factor),win(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+73728*68
    run([ODIN,'build','tools/check_action_target_gate','-out:build/check_action_target_gate'])
    checker=ROOT/'build/check_action_target_gate';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(paths[0]),str(table)])
    counts=Counter();samples={}
    for k in range(73728):
        b=raw[12+k*68:12+(k+1)*68];pc=struct.unpack_from('<I',b,4)[0];bound=struct.unpack_from('<i',b,56)[0];accepted=struct.unpack_from('<I',b,64)[0]
        counts[f'PC{pc}']+=1;counts['accepted' if accepted else 'rejected']+=1;counts['zero_bounds']+=bound==0;counts['refills']+=struct.unpack_from('<I',b,32)[0]==50999
        samples.setdefault((pc,accepted,bound==0),k)
    bad=ROOT/'build/action-target-gate-mutated.bin';bad.write_bytes(raw);tests=[12+k*68+offset for k in samples.values() for offset in [40,44,48,52,56,60,64]]
    for pos in tests:
        with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
        result=subprocess.run([str(checker),str(bad),str(table)],capture_output=True)
        assert result.returncode==3,(pos,result.returncode,result.stdout,result.stderr)
        with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
    bad.unlink();paths[1].unlink()
    sources=['tools/penalty_oracle/action_target_gate.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_gate.py','tools/check_action_target_gate/main.odin','src/sim/numeric/action_target_gate.odin','src/sim/numeric/action_target_factor.odin','src/sim/numeric/shot_binary.odin','src/sim/geometry/action_target_gate.odin','src/sim/random/traced.odin','src/sim/random/stream.odin']
    report=dict(date='2026-10-24',target_sha256=TARGET,cases=73728,mismatches=0,counts=dict(counts),repeat_identical=True,mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),factor_corpus_sha256=digest(factor),table_sha256=digest(table),sources_sha256={s:digest(ROOT/s)for s in sources},entry='006C8D8F',exits=['006C8DE5','006C986B'],limitations=['Independent original block with captured prior factor/distance and explicit base3/5/10; role selection and dispatcher not included.','Actual original PRNG and __ftol execute; acceptance is only this gate, never winner selection.','Accepted path stops before action-choice RNG(4); rejected path stops before candidate iteration.','No live coverage claimed.'])
    (ROOT/'research/experiments/action-target-gate-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
