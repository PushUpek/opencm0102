#!/usr/bin/env python3
"""Read queue state only from the verified, already-running isolated game."""
import json,subprocess,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,WINE,CC,digest,run
from capture_match import isolated_paths

def main():
 for path in ['game/cm0102.exe','build/runtime-game/cm0102.exe']:assert digest(ROOT/path)==TARGET
 run([CC,'-O2','-Wall','-Wextra','-Werror','tools/runtime_probe/main.c','-lpsapi','-o','build/notify_runtime_probe.exe'])
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','tools/runtime_probe/notify_queue_snapshot.c','-lpsapi','-o','build/notify_queue_snapshot.exe'])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];probe=json.loads(run(wine+['build/notify_runtime_probe.exe']));assert isolated_paths(probe,'cm-analysis')
 path=ROOT/'build/notify-queue-live.bin';win='Z:'+str(path).replace('/','\\')
 p=subprocess.run(wine+['build/notify_queue_snapshot.exe',str(probe['pid']),win],cwd=ROOT,capture_output=True,text=True,timeout=45)
 sources=['tools/runtime_probe/capture_notify_queue.py','tools/runtime_probe/notify_queue_snapshot.c','tools/runtime_probe/main.c','tools/runtime_probe/run.py','tools/runtime_probe/capture_match.py']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,bottle='cm-analysis',probe=probe,isolated_module_and_cwd_verified=True,exit_code=p.returncode,queue=json.loads(p.stdout) if p.stdout.strip() else None,sources_sha256={f:digest(ROOT/f) for f in sources},limitations=['Probe briefly suspends individual threads for context and resumes them; queue snapshot itself uses only process reads.','Double-equal reads are not a globally atomic game snapshot.','State inspection does not prove observed expiry/history/notification execution.'])
 if p.returncode==0:
  report['corpus_sha256']=digest(path);report['phase']='live_queue_state_only'
 elif p.returncode==3 and report['queue']:
  report['phase']='waiting_for_loaded_career';report['limitations'].append('Queue or manager context is uninitialized; load a career before observing notification events.')
 else:
  print(p.stderr);raise RuntimeError('Live queue probe failed: '+str(p.returncode))
 (ROOT/'research/experiments/notify-queue-live-result.json').write_text(json.dumps(report,indent=2)+'\n')
 print(json.dumps({k:report[k] for k in ['phase','exit_code','queue']},indent=2))
if __name__=='__main__':main()
