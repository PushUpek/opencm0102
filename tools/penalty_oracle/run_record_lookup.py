#!/usr/bin/env python3
"""Verify original first-match pointer lookup, including null and duplicate identities."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/record_lookup_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/record_lookup.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/record-lookup-original.bin';repeat=ROOT/'build/record-lookup-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes();run(['/opt/homebrew/bin/odin','build','tools/check_record_lookup','-out:build/check_record_lookup']);checker=ROOT/'build/check_record_lookup';output,_=run([str(checker),str(original)]);print(output.strip())
    raw=original.read_bytes();bad=ROOT/'build/record-lookup-mutated.bin';mutations={}
    for name,offset in [('result',12+21),('null_identity',12),('target',12+20)]:
        changed=bytearray(raw);changed[offset]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3;mutations[name]=True
    results=[int.from_bytes(raw[12+i*22+21:12+i*22+22],'little',signed=True) for i in range(20480)];assert set(results)==set(range(-1,20))
    sources=['src/sim/geometry/record_lookup.odin','tools/check_record_lookup/main.odin','tools/penalty_oracle/record_lookup.c','tools/penalty_oracle/run_record_lookup.py','tools/penalty_oracle/main.c','research/functions/choice-dependencies-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='006E1CD0',cases=20480,mismatches=0,repeat_identical=True,all_first_match_indices=True,null_target_matches=True,identical_stored_ids_different_pointer_identities=True,all_slots_inactive=True,records_object_preserved=True,mutations_detected=mutations,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Caller supplies a valid contiguous 20-record array through object+23.','Tokens represent pointer identity, zero is null; no database ID matching.','No complete candidate choice or live equality.'])
    (ROOT/'research/experiments/record-lookup-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
