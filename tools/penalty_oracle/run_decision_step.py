#!/usr/bin/env python3
"""Repeat complete original dispatcher boundary and compare every captured output."""
import json,re,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run
TABLE_SHA='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    table=ROOT/'build/random-table.bin';assert digest(table)==TABLE_SHA
    exe=ROOT/'build/decision_step_oracle.exe'
    run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_step.c','-o',str(exe)])
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),str(original)]
    paths=[ROOT/f'build/decision-step-{suffix}.bin' for suffix in ('original','repeat')];logs=[]
    for p in paths:
        _,log=run(command+['Z:'+str(p).replace('/','\\')]);logs.append(log.strip())
    assert logs[0]==logs[1] and paths[0].read_bytes()==paths[1].read_bytes()
    found=re.fullmatch(r'decision original cases=3072 normal=(\d+) mode4=(\d+) draws=(\d+) recursive=(\d+)',logs[0]);assert found
    raw=paths[0].read_bytes();assert struct.unpack_from('<II',raw)==(0x32545344,3072) and len(raw)==8+3072*8926
    run(['/opt/homebrew/bin/odin','build','tools/check_decision_step','-o:speed','-out:build/check_decision_step'])
    checker=str(ROOT/'build/check_decision_step');output,_=run([checker,str(paths[0]),str(table)])
    assert output.strip()==f'cases=3072 mismatches=0 normal={found[1]} mode4={found[2]} draws={found[3]} recursive={found[4]}'
    mutations={}
    fixed={'exit':6467,'player_word':6471,'cache_identity':6473,'BL':6477,'pressure_sum':6467+13,'frame':6482+0x70,'rng_after':6467+783,'draw_count':6467+795,'list_count':6467+1119,'payload':6467+1121}
    for label,offset in fixed.items():
        bad=bytearray(raw);bad[8+offset]^=1;p=ROOT/f'build/decision-mutated-{label}.bin';p.write_bytes(bad)
        result=subprocess.run([checker,str(p),str(table)],capture_output=True,text=True);assert result.returncode==3 and 'case=0 ' in result.stderr,(label,result.stderr);mutations[label]=True
    recursive_cases=0;root_large=0;root_small=0;changed=0;pressure_zero=0;constant=0;callsites={}
    for i in range(3072):
        b=raw[8+i*8926:8+(i+1)*8926];o=b[6467:];calls=struct.unpack_from('<I',o,795)[0]
        if struct.unpack_from('<H',o,4)[0]!=struct.unpack_from('<H',b,4+0x29)[0]:changed+=1
        if struct.unpack_from('<I',o)[0]==0:
            if b[5682]==255:constant+=1
            elif o[15+0x49]==0:pressure_zero+=1
        for k in range(calls):
            site,depth,bound=struct.unpack_from('<IIi',o,799+k*40);callsites[f'0x{site:08X}']=callsites.get(f'0x{site:08X}',0)+1
            if depth:recursive_cases+=1
            elif abs(bound)>65535:root_large+=1
            else:root_small+=1
    assert recursive_cases==int(found[4]) and root_large and root_small and pressure_zero and constant and changed
    for label,draw_offset,need_depth in (('draw_bound',8,0),('draw_result',12,0),('nested_state',28,1)):
        chosen=None
        for i in range(3072):
            start=8+i*8926;calls=struct.unpack_from('<I',raw,start+6467+795)[0]
            for k in range(calls):
                at=start+6467+799+k*40
                if struct.unpack_from('<I',raw,at+4)[0]==need_depth:chosen=(i,at+draw_offset);break
            if chosen:break
        assert chosen;bad=bytearray(raw);bad[chosen[1]]^=1;p=ROOT/f'build/decision-mutated-{label}.bin';p.write_bytes(bad)
        result=subprocess.run([checker,str(p),str(table)],capture_output=True,text=True);assert result.returncode==3 and f'case={chosen[0]} ' in result.stderr;mutations[label]=True
    sensitive=sum(len({raw[8+(mode*1024+i)*8926+6467:8+(mode*1024+i+1)*8926] for mode in range(3)})>1 for i in range(1024))
    sources=['tools/penalty_oracle/decision_step.c','tools/penalty_oracle/run_decision_step.py','tools/penalty_oracle/pressure_relocations.inc','tools/penalty_oracle/main.c','tools/check_decision_step/main.odin','src/sim/geometry/decision_step.odin','src/sim/geometry/pressure.odin','src/sim/geometry/score_context.odin','src/sim/numeric/decision_arithmetic.odin','src/sim/numeric/truncated_ratio.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','research/functions/decision-continuation-static.json','research/functions/pressure-closure-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,entry='0x007110BB',exclusive_exits=['0x007111F9','0x00711339'],original_cases=3072,mismatches=0,repeat_identical=True,
        normal_exits=int(found[1]),mode4_exits=int(found[2]),rng_calls=int(found[3]),recursive_calls=int(found[4]),root_large_bounds=root_large,root_small_bounds=root_small,
        player_word_changed=changed,pressure_zero_calls=pressure_zero,constant_200_paths=constant,callsites=callsites,precision_sensitive_inputs=sensitive,
        row_bytes=8926,input_end=6467,frame_bytes_per_case=768,normalized_frame_byte_comparisons=3072*768,mutations_detected=mutations,
        all_records_compared_including_nested_calls=True,whole_match_unchanged_outside_subject_29=True,mode4_word_unchanged=True,fixture_tactics_unchanged=True,x87_top_and_control_preserved=True,
        corpus_sha256=digest(paths[0]),table_sha256=TABLE_SHA,sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Synthetic private PE oracle, no live full-boundary capture yet',
            'Original pressure/list/allocator success path in explicit CRT heap mode 0; no OOM/other heap modes',
            '40-byte RNG records captured at actual caller and recursive call, ordered by entry; original RNG executes',
            'Odin nested trace companion replays child calls on copied states using verified bounded core and checks final state, without consuming main state twice',
            'Frame excludes actual return-address word and normalizes list head/tail pointers to logical ordinals',
            'Native initial list lengths 0/1, up to two appended full 446-byte payloads; heap addresses excluded',
            'Mode-4 outcome stops before 00711339, where the subsequent word write is outside this boundary',
            'No full action, score update, or full-match equality claim; shared loader patches an unused penalty fragment'])
    (ROOT/'research/experiments/decision-step-result.json').write_text(json.dumps(report,indent=2)+'\n');assert digest(original)==TARGET
    print(output.strip()+f' repeat=true mutations={len(mutations)} precision_sensitive={sensitive}')
if __name__=='__main__':main()
