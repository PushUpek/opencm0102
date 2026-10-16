#!/usr/bin/env python3
"""Run original pressure/list and exhaustive x87 oracles, repeat, compare Odin."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
    logs={};paths={}
    for name in ('pressure','pressure_numeric'):
        exe=ROOT/f'build/{name}_oracle.exe';run([CC,'-O2','-Wl,--image-base,0x10000000',f'tools/penalty_oracle/{name}.c','-o',str(exe)])
        paths[name]=[ROOT/f'build/{name.replace("_","-")}-{suffix}.bin' for suffix in ('original','repeat')]
        values=[]
        for p in paths[name]:
            _,log=run(command+[str(exe),str(original),'Z:'+str(p).replace('/','\\')]);values.append(log.strip())
        assert values[0]==values[1] and paths[name][0].read_bytes()==paths[name][1].read_bytes();logs[name]=values[0]
    raw=paths['pressure'][0].read_bytes();numeric=paths['pressure_numeric'][0].read_bytes()
    assert struct.unpack_from('<II',raw)==(0x32535250,1536) and len(raw)==8+1536*7013
    assert struct.unpack_from('<II',numeric)==(0x314e5250,3146112) and len(numeric)==8+3146112*4
    results={}
    for name,folder in (('pressure','tools/check_pressure'),('pressure_numeric','tools/check_pressure_numeric')):
        exe=ROOT/f'build/check_{name}';run(['/opt/homebrew/bin/odin','build',folder,'-o:speed','-out:'+str(exe)])
        output,_=run([str(exe),str(paths[name][0])]);assert 'mismatches=0' in output;results[name]=output.strip()
    mutations={}
    for label,offset in (('count',5670),('sum',5671),('list_count',5673),('payload',5675)):
        bad=bytearray(raw);bad[8+offset]^=1;p=ROOT/f'build/pressure-mutated-{label}.bin';p.write_bytes(bad)
        r=subprocess.run([str(ROOT/'build/check_pressure'),str(p)],capture_output=True,text=True);assert r.returncode==3 and 'case=0 ' in r.stderr;mutations[label]=True
    bad=bytearray(numeric);bad[8]^=1;p=ROOT/'build/pressure-numeric-mutated.bin';p.write_bytes(bad)
    r=subprocess.run([str(ROOT/'build/check_pressure_numeric'),str(p)],capture_output=True,text=True);assert r.returncode==3 and 'case=0 ' in r.stderr;mutations['numeric']=True
    for label in ('appended_payload','append_order'):
        bad=bytearray(raw);chosen=None
        for i in range(1536):
            start=8+i*7013;existing=raw[start+5658];length=struct.unpack_from('<H',raw,start+5673)[0]
            first=start+5675+existing*446
            if label=='appended_payload' and length>existing:
                bad[first]^=1;chosen=i;break
            if label=='append_order' and length-existing==2 and raw[first:first+446]!=raw[first+446:first+892]:
                bad[first:first+446],bad[first+446:first+892]=raw[first+446:first+892],raw[first:first+446];chosen=i;break
        assert chosen is not None
        p=ROOT/f'build/pressure-mutated-{label}.bin';p.write_bytes(bad)
        r=subprocess.run([str(ROOT/'build/check_pressure'),str(p)],capture_output=True,text=True);assert r.returncode==3 and f'case={chosen} ' in r.stderr;mutations[label]=True
    precision_differences=0;numeric_differences=0
    for i in range(512):
        if len({raw[8+(mode*512+i)*7013+5670:8+(mode*512+i+1)*7013] for mode in range(3)})>1:precision_differences+=1
    width=8193*128*4
    for i in range(8193*128):
        if len({numeric[8+mode*width+i*4:12+mode*width+i*4] for mode in range(3)})>1:numeric_differences+=1
    assert precision_differences>0 and numeric_differences>0
    sources=['tools/penalty_oracle/pressure.c','tools/penalty_oracle/pressure_numeric.c','tools/penalty_oracle/pressure_relocations.inc','tools/penalty_oracle/run_pressure.py','tools/penalty_oracle/main.c','tools/check_pressure/main.odin','tools/check_pressure_numeric/main.odin','src/sim/geometry/pressure.odin','src/sim/numeric/truncated_ratio.odin','src/sim/numeric/dyadic.odin','research/functions/pressure-closure-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='0x006BCBD0',original_cases=1536,scalar_comparisons=4608,payload_byte_comparisons=2055168,mismatches=0,
        numeric_cases=3146112,numeric_mismatches=0,repeat_identical=True,mutations_detected=mutations,
        precision_sensitive_helper_inputs=precision_differences,precision_sensitive_numeric_inputs=numeric_differences,
        original_logs=logs,odin_results=results,heap_mode=0,allocations='original CRT/operator new/list constructor, real Win32 HeapAlloc on a private heap',
        normalized_match_and_link_pointers=True,match_tactics_rng_unchanged=True,x87_top_and_control_preserved=True,
        fixture_case_count_per_precision=512,fixture_seed=0x6bcbd0,record_bytes=7013,
        corpus_sha256={name:digest(p[0]) for name,p in paths.items()},sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Synthetic oracle, not live capture or extended player+29 dispatcher port',
            'Original successful allocation path in explicitly selected CRT heap mode 0; no OOM/new-handler/other-heap-mode equality claim',
            'Original list node links, sizes, order and all payload bytes checked; native fixture existing list lengths 0/1, repeated identities and permuted cell order',
            'Odin returns logical append payloads; machine heap-pointer identity is excluded',
            'Numeric closure exhaustive for integer -4096..4096, divisor 1..128, PC24/53/64, round-nearest arithmetic then truncation',
            'Normalized input roster supports 40 identities; native fixtures use twelve and cell length <=11, signed nonpositive counts',
            'Eight absolute operands relocated; HeapAlloc IAT bound to actual Win32 function, private heap handle and mode globals initialized explicitly',
            'Shared loader patches an unused penalty fragment; no original game file changes'])
    (ROOT/'research/experiments/pressure-result.json').write_text(json.dumps(report,indent=2)+'\n')
    assert digest(original)==TARGET
    print(results['pressure']);print(results['pressure_numeric']);print(f'repeat=true precision_sensitive_helper={precision_differences} numeric={numeric_differences} mutations=7')
if __name__=='__main__':main()
