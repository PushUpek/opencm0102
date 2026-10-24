#!/usr/bin/env python3
"""Independent native admission arithmetic + actual PRNG, not full selector."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    run([CC,*FLAGS,'tools/penalty_oracle/action_target_score.c','-o','build/action_target_score_oracle.exe'])
    paths=[ROOT/f'build/action-target-score-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/action_target_score_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+24576*1280
    run([ODIN,'build','tools/check_action_target_score','-out:build/check_action_target_score'])
    checker=ROOT/'build/check_action_target_score';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(paths[0]),str(table)])
    counts=Counter();samples={}
    for k in range(24576):
        b=raw[12+k*1280:12+(k+1)*1280];pc=struct.unpack_from('<I',b,4)[0];draw_count=struct.unpack_from('<I',b,1276)[0];score=struct.unpack_from('<i',b,936)[0];relation=struct.unpack_from('<I',b,952)[0]
        counts[f'PC{pc}']+=1;counts['relation_calls']+=relation;counts['zone_calls']+=struct.unpack_from('<I',b,948)[0];counts['command_changed']+=b[903]!=struct.unpack_from('<I',b,940)[0]
        for j in range(draw_count):
            site,bound=struct.unpack_from('<I4xi',b,956+j*40);counts[f'{site:08x}']+=1;counts['negative_bounds']+=bound<0;counts['zero_bounds']+=bound==0;counts['refills']+=struct.unpack_from('<I',b,976+j*40)[0]==50999
        samples.setdefault((pc,relation!=0,draw_count>1,score<0),k)
    bad=ROOT/'build/action-target-score-mutated.bin';bad.write_bytes(raw);tests=[12+k*1280+offset for k in samples.values() for offset in [920,924,928,932,936,940,944,948,952,1276]]
    for site in [0x6c9569,0x6c95a6,0x6c95af,0x6c95c0,0x6c95ec,0x6c95fa]:
        pos=next(12+k*1280+956+j*40 for k in range(24576)for j in range(struct.unpack_from('<I',raw,12+k*1280+1276)[0])if struct.unpack_from('<I',raw,12+k*1280+956+j*40)[0]==site)
        tests += [pos+j for j in range(0,40,4)]
    for pos in tests:
        with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
        result=subprocess.run([str(checker),str(bad),str(table)],capture_output=True)
        assert result.returncode==3,(pos,result.returncode,result.stdout,result.stderr)
        with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
    bad.unlink();paths[1].unlink()
    sources=['tools/penalty_oracle/action_target_score.c','tools/penalty_oracle/action_target_factor_support.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_target_score.py','tools/check_action_target_score/main.odin','src/sim/numeric/action_player_factor.odin','src/sim/random/traced.odin','src/sim/numeric/shot_binary.odin','src/sim/geometry/action_target_score.odin','src/sim/random/traced.odin','src/sim/random/stream.odin']
    report=dict(date='2026-10-24',target_sha256=TARGET,cases=24576,mismatches=0,counts=dict(counts),repeat_identical=True,baseline_observed_identical=True,arena_CW_TOP_unchanged=True,mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={s:digest(ROOT/s)for s in sources},entry='006C955D',exits=['006C9613'],limitations=['Complete base score and conditional bonus006C955D..006C9613, PC24/53/64 and signed low-byte factor.','Actual7165B0,70DF40 and5407E0 execute; native relation fixture uses same-club class0 and an explicit signed relation word. General relation resolution is not ported.','No later action classification, final score, winner loop or downstream action.'])
    (ROOT/'research/experiments/action-target-score-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
