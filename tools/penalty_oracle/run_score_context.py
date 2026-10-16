#!/usr/bin/env python3
"""Repeat original score-context oracle; compare all six byte outputs in Odin."""
import json,subprocess,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/score_context.c','-o','build/score_context_oracle.exe'])
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(ROOT/'build/score_context_oracle.exe'),str(original)]
    paths=[ROOT/'build/score-context-original.bin',ROOT/'build/score-context-repeat.bin'];logs=[]
    for p in paths:
        _,log=run(command+['Z:'+str(p).replace('/','\\')]);logs.append(log.strip())
    assert logs==['score-context original cases=262144']*2 and paths[0].read_bytes()==paths[1].read_bytes()
    raw=paths[0].read_bytes();assert struct.unpack_from('<II',raw)==(0x31524353,262144) and len(raw)==8+262144*18
    run(['/opt/homebrew/bin/odin','build','tools/check_score_context','-o:speed','-out:build/check_score_context'])
    checker=str(ROOT/'build/check_score_context');output,_=run([checker,str(paths[0])]);assert output.strip()=='cases=262144 comparisons=1572864 mismatches=0'
    for field in range(6):
        mutated=bytearray(raw);mutated[8+12+field]^=1;p=ROOT/f'build/score-context-mutation-{field}.bin';p.write_bytes(mutated)
        result=subprocess.run([checker,str(p)],capture_output=True,text=True);assert result.returncode==3 and 'case=0 ' in result.stderr
    special=sum(raw[8+i*18+14]==1 for i in range(262144));assert special>0
    sources=['tools/penalty_oracle/score_context.c','tools/penalty_oracle/run_score_context.py','tools/penalty_oracle/main.c','tools/check_score_context/main.odin','src/sim/geometry/score_context.odin','research/functions/decision-continuation-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='0x006CE310',original_cases=262144,comparisons=1572864,mismatches=0,repeat_identical=True,mutated_outputs_detected=6,special_flag_cases=special,
        input_bytes=12,output_bytes=6,corpus_sha256=digest(paths[0]),no_match_fixture_or_rng_writes=True,
        groups=['all 65536 signed fixture types','all 65536 current score byte pairs','all 65536 previous score byte pairs','65536 generated inputs including full side/mode bytes'],
        sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Five distinct output pointers as at dispatcher; aliasing output pointers not modeled','AL only return contract; unspecified upper bits excluded','Helper computation only, not player+29 write or extended dispatcher','No RNG calls; unchanged raw private PE RNG bytes not an initialized game stream','Shared loader patches an unused penalty fragment','Synthetic corpus, no live helper capture in this report'])
    (ROOT/'research/experiments/score-context-result.json').write_text(json.dumps(report,indent=2)+'\n');assert digest(original)==TARGET
    print(output.strip()+f' repeat_identical=true output_mutations=6 special_flag_cases={special}')
if __name__=='__main__':main()
