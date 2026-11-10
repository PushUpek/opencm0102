#!/usr/bin/env python3
"""Validate actual coach scoring fragments, real callees and CRT conversions."""
import argparse
import json
import subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

CASES={
    'history':dict(size=160,outputs=[140,144],scope='006E3DCF..006E4321 with real007C1E30/007C3920/007C2150. Raw history records, aggregate age cap, binary32 stores, signed-byte contributions, country/club history and average/trait45. Explicit coach/joining-date decay is outside this domain.'),
    'ability':dict(size=176,outputs=[160,164,168,172],scope='006E3623..006E3C0E with real006E86D0,005B7D20 and004CF5A0. Raw records and database/link graph; no explicit coach or club owner, no joining-date decay, no minimum threshold. Policy1/20/40/80/100, active/bench durations, period495, signed-byte elapsed time and original16-bit potential merge. Policy4/10 remain unsupported.'),
    'tactical':dict(size=104,outputs=[100],scope='Complete006E4321..006E4860. Raw signed player attributes, ordered64-bit options/slot/team tests and actual CRT FTOL, including unused high32 bits.'),
    'condition':dict(size=80,outputs=[64,68,72,76],scope='006E50AD..006E5232 with real0062C3D0. Raw recovery delta and live energy/reserve, period495, signed-short conversion, condition squaring and low-condition/slot-2 terminal values. Stops before potentially mutating0062ED70. Initial condition is an intermediate register input, not claimed to validate0062C590.'),
    'final':dict(size=48,outputs=[40,44],scope='006E6092..006E615F with actual CRT945640. Staff bounds, raw club/nation flags and pointer equality (including null/null), binary64 spill of score*1.05, signed32 wrapping and low32 bits of FISTP QWORD. Checks adjusted position and final result; starts with intermediate score/position and stops before optional human-list tail.'),
}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--only',choices=CASES)
    args=parser.parse_args()
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    for name,config in CASES.items():
        if args.only and name!=args.only:continue
        stem='coach_'+name+'_score';label='coach-'+name+'-score'
        native=ROOT/('build/'+stem+'_original.exe');checker=ROOT/('build/g2-check-'+label)
        run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/'+stem+'.c','-o',str(native)])
        run(['/opt/homebrew/bin/odin','build','tools/check_'+stem,'-o:speed','-out:'+str(checker)])
        files=[ROOT/('build/g2-'+label+'-'+suffix+'.bin') for suffix in ['original','repeat']]
        win=lambda p:'Z:'+str(p).replace('/','\\')
        for path in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
        assert files[0].read_bytes()==files[1].read_bytes()
        output,_=run([str(checker),str(files[0])]);assert output=='cases=196608 '+stem+'=true mismatches=0'
        detected=[]
        for offset in config['outputs']:
            raw=bytearray(files[0].read_bytes());raw[12+offset]^=1
            bad=ROOT/('build/g2-'+label+'-mutated.bin');bad.write_bytes(raw)
            rejected=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True)
            assert rejected.returncode==3 and 'mismatch' in rejected.stderr
            detected.append(offset)
        paths=['tools/penalty_oracle/'+stem+'.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_score_components.py','tools/check_'+stem+'/main.odin']
        paths += [str(p.relative_to(ROOT)) for folder in ['records','numeric','penalty'] for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
        report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=196608,precisions=[24,53,64],mismatches=0,repeat_identical=True,mutated_result_offsets_detected=detected,control_word_and_top_preserved=True,checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(native),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p) for p in paths},scope=config['scope']+' Controlled component inputs; no injected helper results and no extra completed G2 roots. Not complete006E2F20.')
        (ROOT/'research/experiments'/(label+'-2026-11-09.json')).write_text(json.dumps(report,indent=2)+'\n')
        print(output+'; repeat and '+str(len(detected))+' output mutations PASS',flush=True)

if __name__=='__main__':main()
