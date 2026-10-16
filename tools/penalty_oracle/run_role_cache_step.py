#!/usr/bin/env python3
"""Repeat the original dispatcher decision span, retaining full inputs/outputs."""
import json,re,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/role_cache_step.c','-o','build/role_cache_step_oracle.exe'])
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(ROOT/'build/role_cache_step_oracle.exe'),str(original)]
    outputs=[ROOT/'build/role-cache-step-original.bin',ROOT/'build/role-cache-step-repeat.bin'];logs=[]
    for p in outputs:
        _,log=run(command+['Z:'+str(p).replace('/','\\')]);logs.append(log.strip())
    assert logs[0]==logs[1] and outputs[0].read_bytes()==outputs[1].read_bytes()
    found=re.fullmatch(r'role-cache original cases=(\d+) private_rng=(\[.*\])',logs[0]);assert found
    assert int(found[1])==12288 and outputs[0].stat().st_size==8+12288*477
    assert struct.unpack_from('<II',outputs[0].read_bytes())==(0x32534352,12288)
    sources=['tools/penalty_oracle/role_cache_step.c','tools/penalty_oracle/run_role_cache_step.py','tools/penalty_oracle/main.c','research/functions/role-cache-step-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
        entry='0x00711046',exit_before='0x007110BB',original_cases=12288,
        output_sha256=digest(outputs[0]),repeat_identical=True,header_bytes=8,record_bytes=477,
        record_format='u32 precision; 376-byte input; 97-byte output, little endian',
        fixture_seed=0x571106,fixture_rng='LCG 1664525*x+1013904223, fixture generation only',
        precision_modes=[24,53,64],scenarios_per_mode=4096,targeted_scenarios_per_mode=16,
        private_pe_rng_raw=json.loads(found[2]),rng_calls_in_complete_static_graph=0,
        match_unchanged_outside_two_caches_and_80_slot_bytes=True,tactics_and_rng_unchanged=True,
        scratch_locals_49_and_4c_zero=True,x87_top_and_control_preserved=True,
        sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Original 117-byte dispatcher span with complete relative-call dependencies',
            'Five absolute operands relocated and exclusive exit redirected in private PE',
            'Shared PE loader also patches an unused penalty fragment',
            'Subject match must be valid; candidate matches may be null; cache pointers limited to captured 40 players or null',
            'Input coordinates on pitch and player sides 0/1; parent guards outside this boundary',
            'Both caches and slot changes measured, not a full match action or score event',
            'No RNG calls in this closure; raw private PE globals are not an initialized live stream',
            'Synthetic corpus is separate from live evidence'])
    (ROOT/'research/experiments/role-cache-step-original-result.json').write_text(json.dumps(report,indent=2)+'\n')
    assert digest(original)==TARGET
    print(logs[0]+' repeat_identical=true')
if __name__=='__main__':main()
