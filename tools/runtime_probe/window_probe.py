#!/usr/bin/env python3
"""Capture visible windows of the already-running isolated CM test process."""
import json,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest
from capture_match import isolated_paths

def main():
    original=ROOT/'game/cm0102.exe'
    if digest(original)!=TARGET:raise RuntimeError('Unexpected original EXE')
    run([CC,'-O2','-Wall','-Wextra','-Werror','tools/runtime_probe/main.c','-lpsapi','-o','build/runtime_probe.exe'])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui']
    probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    if not isolated_paths(probe,'cm-analysis'):raise RuntimeError('Process isolation not confirmed')
    run([CC,'-O2','-Wall','-Wextra','-Werror','tools/runtime_probe/window_probe.c','-lgdi32','-luser32','-o','build/window_probe.exe'])
    prefix=ROOT/'build/game-window'
    result=json.loads(run(wine+[str(ROOT/'build/window_probe.exe'),str(probe['pid']),'Z:'+str(prefix).replace('/','\\')]))
    report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'method':'WinAPI visible windows filtered by verified test-game PID; client-area GDI capture','probe':probe,'result':result,'sources_sha256':{p:digest(ROOT/p) for p in ['tools/runtime_probe/window_probe.c','tools/runtime_probe/window_probe.py','tools/runtime_probe/capture_match.py','tools/runtime_probe/main.c','tools/runtime_probe/run.py']},'limitations':['GDI capture may be black or stale for DirectDraw; visual inspection required','No keyboard/mouse input sent','Process and window samples are not atomic']}
    (ROOT/'research/experiments/game-window-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(result))
if __name__=='__main__':main()
