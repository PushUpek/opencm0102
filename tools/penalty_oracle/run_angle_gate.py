#!/usr/bin/env python3
"""Repeat original angle closure and compare all outputs, x87 thresholds and RNG."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run
TABLE_SHA='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    table=ROOT/'build/random-table.bin';assert digest(table)==TABLE_SHA
    exe=ROOT/'build/angle_gate_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/angle_gate.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/angle-gate-original.bin';repeat=ROOT/'build/angle-gate-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_angle_gate','-o:speed','-out:build/check_angle_gate']);checker=ROOT/'build/check_angle_gate';output,_=run([str(checker),str(original),str(table)]);print(output.strip())
    raw=original.read_bytes();assert struct.unpack_from('<III',raw)==(0x31474e41,24,4096)
    size=4+216*23+4096*96;records=[]
    for scenario in range(24):
        start=12+scenario*size+4+216*23
        records.append([raw[start+i*96:start+(i+1)*96] for i in range(4096)])
    mutations={};bad=ROOT/'build/angle-gate-mutated.bin'
    # Each mutation must be caught in the exact chosen row, rather than by a later mismatch.
    def mutate(name,scenario,index,offset):
        changed=bytearray(raw);at=12+scenario*size+4+216*23+index*96+offset;changed[at]^=1;bad.write_bytes(changed)
        p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3 and f'scenario={scenario} query={index} ' in p.stderr,(name,p.stderr);mutations[name]=True
    for name,offset in [('accepted',33),('output_byte',34),('threshold',36),('state_after',38),('box_result',95)]:mutate(name,0,0,offset)
    chosen=next((s,i) for s,rs in enumerate(records) for i,b in enumerate(rs) if struct.unpack_from('<I',b,50)[0])
    for name,offset in [('draw_count',50),('draw_bound',62),('draw_result',66),('draw_before',70),('draw_after',82)]:mutate(name,*chosen,offset)
    sensitive=sum(len({records[p*8+f][i][33:] for p in range(3)})>1 for f in range(8) for i in range(4096))
    flat=[b for rs in records for b in rs];draws=[b for b in flat if struct.unpack_from('<I',b,50)[0]]
    sources=['src/sim/geometry/angle_gate.odin','src/sim/geometry/angle_corridor.odin','src/sim/geometry/corridor.odin','src/sim/geometry/distance.odin','src/sim/numeric/angle_threshold.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_angle_gate/main.odin','tools/penalty_oracle/angle_gate.c','tools/penalty_oracle/run_angle_gate.py','tools/penalty_oracle/main.c']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='006F9F90',original_closure=['006CB9B0','00714D30','006CBC00','006CD330 mode 2','00945640','0090CFC0','009469FA'],cases=len(flat),mismatches=0,repeat_identical=True,precisions=[24,53,64],precision_sensitive_inputs=sensitive,rng_calls=len(draws),rng_zero_bounds=sum(struct.unpack_from('<i',b,62)[0]==0 for b in draws),rng_max_bound=max(struct.unpack_from('<i',b,62)[0] for b in draws),signed_negative_corridor_counts=sum(b[34]>=128 for b in draws),thresholds_observed=sum(b[35]!=0 for b in flat),box_true_observed=sum(b[95]!=0 for b in flat),accepted=sum(b[33] for b in flat),mutations_detected=mutations,whole_match_unchanged=True,x87_cw_top_preserved=True,table_sha256=digest(table),corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Pitch endpoints and finite float domain zero or magnitude 2^-32..5000 on executed numeric paths.','Selected runtime angle-table word is an explicit input; no reconstruction of table initialization or football meaning.','Mode 0 and equal-angle early return retain unused float bits, including NaN/Inf fixtures.','Match side 0/1 equals subject side; mismatched side fields outside the normalized input domain.','Separate nonaliasing output byte; input/output aliases outside this oracle domain.','Only CD330 mode 2 is reachable from this closure.','No complete 006C6A30 or live-match equality.'])
    assert sensitive and report['box_true_observed'] and report['rng_zero_bounds'] and report['signed_negative_corridor_counts'];(ROOT/'research/experiments/angle-gate-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
