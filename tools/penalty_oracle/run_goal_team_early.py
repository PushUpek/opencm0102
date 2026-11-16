#!/usr/bin/env python3
"""Repeat original006D4B70; check ordered RNG and qualification-call observation."""
import json,struct,subprocess
from datetime import datetime,timezone
from pathlib import Path
from run import ROOT,TARGET,CC,WINE,digest
from prepare_goal_team_early import prepare


def main():
    prepare();original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    native=ROOT/'build/goal-team-early-original.exe';checker=ROOT/'build/check-goal-team-early'
    subprocess.run([CC,'-O0','-Ibuild','-Wl,--image-base,0x10000000','tools/penalty_oracle/goal_team_early.c','-o',str(native)],cwd=ROOT,check=True)
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/check_goal_team_early','-o:speed','-out:'+str(checker)],cwd=ROOT,check=True)
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),str(original)]
    files=[ROOT/'build/goal-team-early-original.bin',ROOT/'build/goal-team-early-repeat.bin']
    for path in files:subprocess.run(wine+[str(path)],cwd=ROOT,check=True,capture_output=True)
    raw=files[0].read_bytes();assert raw==files[1].read_bytes() and len(raw)==12+19968*148
    command=[str(checker),str(files[0]),str(ROOT/'build/random-table.bin')]
    result=subprocess.run(command,cwd=ROOT,text=True,capture_output=True);assert result.returncode==0,result.stderr
    qualification=next(k for k in range(19968) if struct.unpack_from('<I',raw,12+k*148+104)[0])
    draw=next(k for k in range(19968) if struct.unpack_from('<I',raw,12+k*148+100)[0])
    mutations=[]
    for label,offset in [('return',12+96),('qualification',12+qualification*148+104),('rng-bound',12+draw*148+112)]:
        changed=bytearray(raw);changed[offset]^=1;path=ROOT/'build'/('goal-team-early-mutated-'+label+'.bin');path.write_bytes(changed)
        tested=subprocess.run([str(checker),str(path),command[2]],cwd=ROOT,text=True,capture_output=True)
        assert tested.returncode==3,(label,tested.returncode,tested.stderr)
        mutations.append(dict(kind=label,offset=offset,exit=tested.returncode))
    sources=['src/sim/geometry/goal_team_early.odin','tools/check_goal_team_early/main.odin','tools/penalty_oracle/goal_team_early.c','tools/penalty_oracle/prepare_goal_team_early.py','tools/penalty_oracle/run_goal_team_early.py']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=19968,mismatches=0,
                repeat_identical=True,mutations=mutations,stdout=result.stdout,
                corpus_sha256=digest(files[0]),native_exe_sha256=digest(native),checker_sha256=digest(checker),
                sources_sha256={p:digest(ROOT/p) for p in sources},
                scope='Full original006D4B70 in a private relocated PE. Clock0..330, all13 goal-team codes, three x87 precisions, marked/competition guards, raw manager/secondary inputs excluding qualification. Exact outer RNG and actual0048F150 call counts. Original and observed passes agree; ABI/SEH/CW/TOP and match footprint checked. No live-game helper answer or substituted helper implementation. Later history/statistics and minute31+ remain unsupported.')
    (ROOT/'research/experiments/goal-team-early-2026-11-16.json').write_text(json.dumps(report,indent=2)+'\n')
    print(result.stdout.strip());print('repeat PASS; mutations=3 rejected')

if __name__=='__main__':main()
