#!/usr/bin/env python3
"""Compare original record graph/index/pointer lookup closure with Odin."""
import json,re,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/external_lookup_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/external_lookup.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/external-lookup-original.bin';repeat=ROOT/'build/external-lookup-repeat.bin';coverage=[]
    for path in (original,repeat):
        _,stderr=run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
        counts={key:int(value) for key,value in re.findall(r'(parent_calls|availability05_calls|availability06_calls)=(\d+)',stderr)}
        assert len(counts)==3 and all(counts.values()),stderr
        coverage.append(counts)
    raw=original.read_bytes();assert raw==repeat.read_bytes() and coverage[0]==coverage[1]
    run(['/opt/homebrew/bin/odin','build','tools/check_external_lookup','-out:build/check_external_lookup']);checker=ROOT/'build/check_external_lookup'
    output,_=run([str(checker),str(original)]);print(output.strip())
    bad=ROOT/'build/external-lookup-mutated.bin';mutations={}
    tests=[('eligible',0,2063,1),('index',0,2064,1),('pointer_identity',0,2068,1),('club_id',0,12,1),('selector',0,2062,128),('subject',0,2050,128),('base_count_domain',0,3,128)]
    row8=raw[12+8*2072:];base,generated=struct.unpack_from('<ii',row8);tests.append(('generated_parent_identity',8,130+4*(base-2*generated+1),128))
    for name,k,offset,mask in tests:
        changed=bytearray(raw);changed[12+k*2072+offset]^=mask;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    rows=[raw[12+k*2072:12+(k+1)*2072] for k in range(12288)]
    indices=[struct.unpack_from('<i',b,2064)[0] for b in rows];tokens=[struct.unpack_from('<I',b,2068)[0] for b in rows]
    assert any(b[2063] for b in rows) and any(not b[2063] for b in rows) and -1 in indices and any(tokens) and 0 in tokens
    sources=['src/sim/records/external_lookup.odin','tools/check_external_lookup/main.odin','tools/penalty_oracle/external_lookup.c','tools/penalty_oracle/external_lookup_relocations.inc','tools/penalty_oracle/run_external_lookup.py','tools/penalty_oracle/main.c','research/functions/external-lookup-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='00897DC0 -> 008982B0 -> 00600A50 / 005409B0 / 0053B900 / 0053B3D0 / 005FD480 / 005FD6B0',cases=12288,comparisons=36864,mismatches=0,repeat_identical=True,actual_helper_calls=coverage[0],eligible=sum(bool(b[2063]) for b in rows),index_minus_one=indices.count(-1),null_returns=tokens.count(0),returned_record_identities=sorted(set(tokens)-{0}),parent_walk_max_generated_records=3,mutations_detected=mutations,input_records_tables_preserved=True,rng_and_x87_preserved=True,diagnostic_state_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Non-null valid object/club, selector 0 or 1, finite valid parent graph and required tables. Diagnostic UI paths are excluded, not mocked.','00600A50 is closed only for original caller arguments (club,1,1,0,0), not generic modes.','Globals base_count<=1000000, 0<=generated_count<=base_count/2, bounded years/record IDs. Caller supplies runtime table contents and identity mapping.','Native corpus has four club identities, four competition identities, 17 availability records and 160 mapping/manager entries; varying base count 32/64/128.','Tokens preserve AE23BC record pointer identity; payload initialization and full caller integration remain open.','21 absolute references fingerprinted/rebased; three passive entry counters replay original prologues. Shared loader patches an unrelated unused penalty fragment.','Full candidate choice and live equality remain open.'])
    (ROOT/'research/experiments/external-lookup-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','returned_record_identities')}))
if __name__=='__main__':main()
