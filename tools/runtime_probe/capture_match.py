#!/usr/bin/env python3
"""Find/capture a match prefix in an already-running isolated CM test process."""
import argparse,json,sys
from pathlib import Path,PureWindowsPath
from datetime import datetime,timezone
from run import ROOT,TARGET,WINE,CC,digest,run


def isolated_paths(snapshot,bottle):
    win=PureWindowsPath(snapshot['module'])
    if len(win.drive)!=2 or win.drive[1]!=':' or not win.is_absolute():return False
    dosdevices=Path.home()/'Library/Application Support/CrossOver/Bottles'/bottle/'dosdevices'
    drive=dosdevices/(win.drive.lower())
    if not drive.is_symlink():return False
    actual=drive.joinpath(*win.parts[1:]).resolve()
    expected=(ROOT/'build/runtime-game/cm0102.exe').resolve()
    expected_cwd='Z:'+str(ROOT/'build/runtime-game').replace('/','\\')+'\\'
    return actual==expected and snapshot.get('cwd')==expected_cwd

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bottle',default='cm-analysis')
    parser.add_argument('--self-test',action='store_true')
    args=parser.parse_args()
    original=ROOT/'game/cm0102.exe'
    if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
    exe=ROOT/'build/match_snapshot.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','tools/runtime_probe/match_snapshot.c','-lpsapi','-o',str(exe)])
    wine=[WINE,'--bottle',args.bottle,'--no-update','--no-gui']
    sources=['tools/runtime_probe/match_snapshot.c','tools/runtime_probe/main.c','tools/runtime_probe/capture_match.py','tools/runtime_probe/run.py','tools/runtime_probe/check_capture_paths.py']
    if args.self_test:
        assert run([sys.executable,'tools/runtime_probe/check_capture_paths.py']).strip()=='path isolation checks=8 mismatches=0'
        prefix=ROOT/'build/match-capture-fixture'
        lines=run(wine+[str(exe),'--self-test','Z:'+str(prefix).replace('/','\\')]).splitlines()
        assert json.loads(lines[0])=={'captured':True,'bytes':0xc4d5}
        result=json.loads(lines[-1])
        details=json.loads(prefix.with_suffix('.json').read_text())
        assert len(details['players'])==40 and details['equal_between_reads']
        assert all(p['side']==p['index']//20 and p['slot']==p['index']%20 and p['self_matches'] for p in details['players'])

        assert result=={'self_test':True,'checks':15,'match_bytes':0xc4d5,'players':40}
        report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'phase':'controlled helper self-test; no game process accessed','result':result,'path_isolation_checks':8,'sources_sha256':{p:digest(ROOT/p) for p in sources},'limitations':['No live match or GUI validation','Fingerprint recognizes only initialized first players of both sides','Capture is a bounded prefix, not a complete API snapshot; referenced staff/player/club records remain outside it']}
        (ROOT/'research/experiments/match-capture-self-test.json').write_text(json.dumps(report,indent=2)+'\n')
        print(json.dumps(result));return
    copy=ROOT/'build/runtime-game/cm0102.exe'
    if digest(copy)!=TARGET:raise RuntimeError('Unexpected runtime copy')
    # Existing probe identifies exactly one CM process and verifies module/CWD.
    run([CC,'-O2','-Wall','-Wextra','-Werror','tools/runtime_probe/main.c','-lpsapi','-o','build/runtime_probe.exe'])
    before=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    if not isolated_paths(before,args.bottle):raise RuntimeError('Process isolation not confirmed')
    scan=json.loads(run(wine+[str(exe),str(before['pid']),'--scan']))
    scan_report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'phase':'read-only candidate scan; GUI and match phase unknown','scan':scan,'probe':before,'sources_sha256':{p:digest(ROOT/p) for p in sources},'limitations':['No candidates means only that the initialized fingerprint was not found in the scanned private memory','GUI state and active match entry not verified','No process memory was modified']}
    (ROOT/'research/experiments/match-scan-result.json').write_text(json.dumps(scan_report,indent=2)+'\n')
    if scan['truncated'] or scan['read_failures'] or len(scan['candidates'])!=1:raise RuntimeError('Need one match and complete bounded scan: '+json.dumps(scan))
    output=ROOT/'build/live-match-prefix.bin';details=ROOT/'build/live-match-prefix.json'
    windows=lambda p:'Z:'+str(p).replace('/','\\')
    run(wine+[str(exe),str(before['pid']),str(scan['candidates'][0]),windows(output),windows(details)])
    after=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe'),str(before['pid'])]))
    if before['module']!=after['module'] or not isolated_paths(after,args.bottle):raise RuntimeError('Process identity changed')
    if digest(original)!=TARGET or digest(copy)!=TARGET:raise RuntimeError('EXE changed')
    report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'phase':'candidate initialized match context; GUI match entry not independently verified','scan':scan,'capture':json.loads(details.read_text()),'output_sha256':digest(output),'probe_before':before,'probe_after':after,'sources_sha256':{p:digest(ROOT/p) for p in sources},'limitations':['Read-only non-atomic capture; equality between two reads does not prove an atomic snapshot','Fingerprint does not prove an active match or known GUI screen','Prefix only; external records need separate collection before API replay','Probe x87 observations are samples, not a PRNG call trace']}
    (ROOT/'research/experiments/live-match-capture-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({'captured_bytes':output.stat().st_size,'prefix_equal_between_reads':report['capture']['equal_between_reads']}))
if __name__=='__main__':main()
