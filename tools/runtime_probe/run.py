#!/usr/bin/env python3
"""Snapshot an already-running isolated CM test process; never starts the game."""
import argparse,hashlib,json,pathlib,subprocess
from datetime import datetime,timezone
ROOT=pathlib.Path(__file__).resolve().parents[2]
WINE='/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine'
CC='/opt/homebrew/bin/i686-w64-mingw32-gcc'
TARGET='0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86'
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def run(args):
    result=subprocess.run(args,cwd=ROOT,capture_output=True,text=True,timeout=60)
    if result.returncode:raise RuntimeError(f'{args[0]} failed: {result.stdout}\n{result.stderr}')
    return result.stdout

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bottle',default='cm-analysis')
    args=parser.parse_args()
    original=ROOT/'game/cm0102.exe';copy=ROOT/'build/runtime-game/cm0102.exe'
    if digest(original)!=TARGET or digest(copy)!=TARGET:raise RuntimeError('Unexpected original/copy EXE hash')
    run([CC,'-O2','-Wall','-Wextra','tools/runtime_probe/main.c','-lpsapi','-o','build/runtime_probe.exe'])
    snapshots=[]
    for _ in range(2):
        snapshot=json.loads(run([WINE,'--bottle',args.bottle,'--no-update','--no-gui',str(ROOT/'build/runtime_probe.exe')]))
        expected_suffix='\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe'
        if not snapshot['module'].endswith(expected_suffix):raise RuntimeError('Unexpected game module: '+snapshot['module'])
        if snapshot.get('cwd')!='Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\':raise RuntimeError('Game CWD is not isolated')
        if not snapshot['threads'] or snapshot['random']['last_va']!=0xad4130:raise RuntimeError('Incomplete snapshot')
        snapshots.append(snapshot)
    if digest(original)!=TARGET or digest(copy)!=TARGET:raise RuntimeError('EXE changed')
    fields=['tools/runtime_probe/main.c','tools/runtime_probe/run.py']
    report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'bottle':args.bottle,'phase':'startup/idle; UI and match entry not confirmed','snapshots':snapshots,'random_stable_between_reads':snapshots[0]['random']==snapshots[1]['random'],'decoded_x87':[{'tid':t['tid'],'control_word':f"0x{t['x87_control_word']:04X}",'precision_control_bits':(t['x87_control_word']>>8)&3,'rounding_control_bits':(t['x87_control_word']>>10)&3} for t in snapshots[0]['threads']],'sources_sha256':{p:digest(ROOT/p) for p in fields},'limitations':['Threads briefly suspended individually for GetThreadContext, then resumed','Global reads and per-thread contexts are not a single atomic process snapshot','Startup observation does not establish control word during a match','Presence of -seed in command line does not establish that its parsing path has run','No GUI interactions or remote code injection in probe']}
    (ROOT/'research/experiments/runtime-startup-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({'threads':len(snapshots[0]['threads']),'random_stable':report['random_stable_between_reads'],'control_words':[r['control_word'] for r in report['decoded_x87']],'isolated_cwd':True}))
if __name__=='__main__':main()
