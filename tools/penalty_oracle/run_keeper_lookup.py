#!/usr/bin/env python3
"""Original keeper cache lookup and every match write vs independent Odin."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/keeper_lookup_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/keeper_lookup.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/keeper-lookup-original.bin';repeat=ROOT/'build/keeper-lookup-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes();run(['/opt/homebrew/bin/odin','build','tools/check_keeper_lookup','-out:build/check_keeper_lookup']);checker=ROOT/'build/check_keeper_lookup';output,_=run([str(checker),str(original)]);print(output)
    size=12+44+131072;changed=next(k for k in range(1024) if raw[12+k*size+56:12+k*size+56+65536]!=raw[12+k*size+56+65536:12+(k+1)*size]);start=12+changed*size;after=start+56+65536
    mutations={};bad=ROOT/'build/keeper-lookup-mutated.bin'
    tests=[('selected',start+8),('home_cache',after+0xf59e),('away_cache',after+0xf5a2),('player_slot',after+0x4796+0x19),('substitute_previous_slot',after+0x4796+0x1a),('unrelated_match_write',after+0x1234)]
    for name,offset in tests:
        altered=bytearray(raw);altered[offset]^=1;bad.write_bytes(altered);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    sources=['src/sim/geometry/keeper_lookup.odin','tools/check_keeper_lookup/main.odin','tools/penalty_oracle/keeper_lookup.c','tools/penalty_oracle/run_keeper_lookup.py','tools/penalty_oracle/main.c']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='006CE110',cases=1024,mismatches=0,repeat_identical=True,checker_output=output.strip(),mutations_detected=mutations,corpus_sha256=digest(original),sources_sha256={s:digest(ROOT/s) for s in sources},limitations=['Synthetic valid roster and tactic pointers, caches null or roster identity.','Both caches and all 65536 match bytes compared, including slot repair.','No RNG or x87 arithmetic in this helper; full shot helper remains separate.'])
    (ROOT/'research/experiments/keeper-lookup-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
