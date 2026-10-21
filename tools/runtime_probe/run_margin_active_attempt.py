#!/usr/bin/env python3
"""Bounded real-match branch acquisition, including verified clean zero-hit exit."""
import argparse,json,subprocess,time,sys
from datetime import datetime,timezone
from pathlib import Path
from run_decision_full_capture import build,SOURCES,POINTS
from run import ROOT,TARGET,WINE,digest,run
from capture_match import isolated_paths
from capture_session import Reader
from capture_decision_full_input import capture_full

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--distance-adjust',action='store_true');p.add_argument('--label',required=True);p.add_argument('--calls',type=int,default=6);p.add_argument('--wait-seconds',type=int,default=120);a=p.parse_args();assert a.label.replace('-','').isalnum() and 1<=a.calls<=32 and 10<=a.wait_seconds<=300
    exe=build(True,a.distance_adjust);hashes={s:digest(ROOT/s) for s in SOURCES};tested=json.loads((ROOT/('research/experiments/decision-distance-tracer-self-test.json' if a.distance_adjust else 'research/experiments/decision-margin-tracer-self-test.json')).read_text());assert tested['sources_sha256']==hashes and tested['exe_sha256']==digest(exe)
    assert digest(ROOT/'game/cm0102.exe')==TARGET and digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda x:'Z:'+str(x).replace('/','\\');probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]));assert isolated_paths(probe,'cm-analysis')
    prefix=ROOT/'build'/a.label;trace=prefix.with_suffix('.jsonl');arm=prefix.with_suffix('.arm');assert not trace.exists() and not arm.exists();reader=Reader(wine,probe['pid']);points=[0x711761 if p==0x7116a7 else p for p in POINTS]+[0x711719];points=([0x7118ea if p==0x711761 else p for p in points]+[0x7117c4,0x71189b,0x7118b4]) if a.distance_adjust else points;before=reader.read([(f'point-{i}',at,1) for i,at in enumerate(points)]);assert len(before)==(81 if a.distance_adjust else 78)
    prefix.with_suffix('.identity.json').write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),probe=probe,target_sha256=TARGET,sources_sha256=hashes,instruction_bytes_before=before),indent=2)+'\n')
    process=subprocess.Popen(wine+[str(exe),'--attach-decision-full',str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),str(a.calls),'confirmed-isolated-copy-margin'],cwd=ROOT)
    print('Waiting for confirmed match arm: '+str(arm),flush=True);captured=[];plan=None;reason='requested_calls';deadline=time.monotonic()+a.wait_seconds
    try:
        for k in range(a.calls):
            ready=Path(str(trace)+f'.{k}.entry.ready')
            while not ready.exists():
                assert process.poll() is None,'Tracer exited unexpectedly'
                if not arm.exists():deadline=time.monotonic()+a.wait_seconds
                if time.monotonic()>deadline:reason='no_further_qualifying_entry_before_deadline';break
                time.sleep(.1)
            if not ready.exists():break
            entry=json.loads(ready.read_text());print('Qualifying entry '+str(k),flush=True);bundle,table=capture_full(wine,probe['pid'],entry,plan);plan=[(r['label'],r['address'],r['size']) for r in bundle['records']]
            (ROOT/'build'/f'{a.label}-{k}.snapshot.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n');(ROOT/'build'/f'{a.label}-{k}.table.bin').write_bytes(table);captured.append(k);Path(str(trace)+f'.{k}.entry.ack').touch();deadline=time.monotonic()+a.wait_seconds
    finally:
        if process.poll() is None:
            for k in range(a.calls):Path(str(trace)+f'.{k}.entry.ack').touch()
            Path(str(arm)+'.stop').touch()
            assert process.wait(timeout=30)==0,'Tracer cleanup pending'
    rows=[json.loads(x) for x in trace.read_text().splitlines()];assert rows[-1]['event']=='finished' and rows[-1]['error']==0 and rows[-1]['completed']==len(captured)
    after=reader.read([(r['label'],r['address'],r['size']) for r in before]);assert before==after
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored_instructions=after),indent=2)+'\n')
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,end_exclusive='007118EA' if a.distance_adjust else '00711761',require_margin=True,requested_calls=a.calls,calls=len(captured),stop_reason=reason,self_test=False,sources_sha256=hashes,wrapper_sha256=digest(ROOT/'tools/runtime_probe/run_margin_active_attempt.py'),exe_sha256=digest(exe),trace_sha256=digest(trace),restored_instruction_count=len(before),limitations=['Read-only entry filter requires actual match byte 5; no input values are forced. A zero-hit attempt is not live branch coverage.'])
    path=ROOT/'research/experiments'/f'{a.label}-capture-result.json';path.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}),flush=True)
    if captured:subprocess.run([sys.executable,'tools/runtime_probe/check_decision_full_capture.py',a.label,'--distance-adjust' if a.distance_adjust else '--score-margin'],cwd=ROOT,check=True)
if __name__=='__main__':main()
