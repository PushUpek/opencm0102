#!/usr/bin/env python3
"""Independent native admission arithmetic + actual PRNG, not full selector."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    run([CC,*FLAGS,'tools/penalty_oracle/action_target_flags.c','-o','build/action_target_flags_oracle.exe'])
    paths=[ROOT/f'build/action-target-flags-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_flags_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+49152*824
    run([ODIN,'build','tools/check_action_target_flags','-out:build/check_action_target_flags'])
    checker=ROOT/'build/check_action_target_flags';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(paths[0]),str(table)])
    counts=Counter();samples={}
    for k in range(49152):
        b=raw[12+k*824:12+(k+1)*824];pc=struct.unpack_from('<I',b,4)[0];bound=struct.unpack_from('<I',b,820)[0];accepted=struct.unpack_from('<I',b,488)[0]==1
        counts[f'PC{pc}']+=1;counts['flag_one' if accepted else 'flag_other']+=1;counts['no_draw_cases']+=bound==0;counts['wide_calls']+=struct.unpack_from('<I',b,492)[0];counts['deep_calls']+=struct.unpack_from('<I',b,496)[0]
        for j in range(bound):
            site=struct.unpack_from('<I',b,500+j*40)[0];counts[f'{site:08x}']+=1;counts['refills']+=struct.unpack_from('<I',b,520+j*40)[0]==50999
        samples.setdefault((pc,accepted,bound==0),k)
    bad=ROOT/'build/action-target-flags-mutated.bin';bad.write_bytes(raw);tests=[12+k*824+offset for k in samples.values() for offset in [476,480,484,488,492,496,820]]
    for site in [0x6c94fb,0x6c9529]:
        pos=next(12+k*824+500+j*40 for k in range(49152)for j in range(struct.unpack_from('<I',raw,12+k*824+820)[0])if struct.unpack_from('<I',raw,12+k*824+500+j*40)[0]==site)
        tests += [pos+j for j in range(0,40,4)]
    for pos in tests:
        with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
        result=subprocess.run([str(checker),str(bad),str(table)],capture_output=True)
        assert result.returncode==3,(pos,result.returncode,result.stdout,result.stderr)
        with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
    bad.unlink();paths[1].unlink()
    sources=['tools/penalty_oracle/action_target_flags.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_flags.py','tools/check_action_target_flags/main.odin','src/sim/numeric/shot_binary.odin','src/sim/random/traced.odin','src/sim/numeric/shot_binary.odin','src/sim/geometry/action_target_flags.odin','src/sim/random/traced.odin','src/sim/random/stream.odin']
    report=dict(date='2026-10-24',target_sha256=TARGET,cases=49152,mismatches=0,counts=dict(counts),repeat_identical=True,baseline_observed_identical=True,arena_CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={s:digest(ROOT/s)for s in sources},entry='006C949B',exits=['006C955D'],limitations=['Full flag block006C949B..006C955D, candidate side0/1,signed bytes,valid PRNG biases.','Keeper presence/position and direct role word are raw inputs; actual original helpers and RNG execute.','No winner selection or downstream action.'])
    (ROOT/'research/experiments/action-target-flags-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
