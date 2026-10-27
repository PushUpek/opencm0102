#!/usr/bin/env python3
"""Challenge a continuous original/port comparison using corrupted expectations."""
import argparse
import json
import struct
import subprocess
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--commentary',action='store_true')
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    prefix=ROOT/'build'/args.label
    corpus=prefix.with_suffix('.corpus.bin')
    trace=prefix.with_suffix('.rng.bin')
    diagnostic=prefix.with_suffix('.dispatch.bin')
    choice=prefix.with_suffix('.choice.json')
    command=[str(ROOT/'build/check-loop-prefix'),str(corpus),str(prefix.with_suffix('.table.bin')),str(trace),str(diagnostic),str(choice)]
    baseline=subprocess.run(command,cwd=ROOT,capture_output=True,text=True,check=True)
    raw=diagnostic.read_bytes();magic,count=struct.unpack_from('<II',raw)
    assert magic==0x31474c44 and len(raw)==8+count*12
    challenges=[('dispatch-'+str(j),4,raw,8+j*12+8) for j in range(count)]
    arena=corpus.read_bytes()
    challenges += [('expected-arena',1,arena,12+36+1048576+0x8ed0),('final-rng',1,arena,12+24)]
    if (struct.unpack_from('<I',arena,16)[0]>>16)&255:
        challenges.append(('continuous-budget',1,arena,18))
    if struct.unpack_from('<I',arena,16)[0]&0x40000000:
        challenges.append(('strong-checkpoint',1,arena,19))
    if struct.unpack_from('<I',arena,16)[0]&0x80000000 and struct.unpack_from('<I',arena,44)[0]==0x006CFFBE:
        challenges.append(('caller-scope',1,arena,19))
    rng=trace.read_bytes();total=struct.unpack_from('<I',rng)[0]
    recursive=next(j+1 for j in range(total-1) if abs(struct.unpack_from('<i',rng,4+j*20+12)[0])>65535)
    challenges += [('recursive-rng-state',3,rng,4+recursive*20+4),('recursive-rng-bound',3,rng,4+recursive*20+12)]
    mutant=prefix.with_suffix('.guard-mutant.bin');results=[]
    try:
        for name,argument,source,offset in challenges:
            changed=bytearray(source);changed[offset]^={'caller-scope':0x80,'strong-checkpoint':0x40}.get(name,1);mutant.write_bytes(changed)
            altered=command.copy();altered[argument]=str(mutant)
            result=subprocess.run(altered,cwd=ROOT,capture_output=True,text=True)
            assert result.returncode==3,(name,result.returncode,result.stdout,result.stderr)
            results.append(dict(kind=name,exit=result.returncode))
        if args.commentary:
            for name in ['commentary-missing','commentary-bound']:
                context=json.loads(choice.read_text())
                assert context['commentary_present']
                if name=='commentary-missing':context['commentary_present']=False
                else:context['commentary']['definitions'][0x2024-0x1f40]['bound']+=1
                mutant.write_text(json.dumps(context))
                altered=command.copy();altered[5]=str(mutant)
                result=subprocess.run(altered,cwd=ROOT,capture_output=True,text=True)
                assert result.returncode==3,(name,result.returncode,result.stdout,result.stderr)
                results.append(dict(kind=name,exit=result.returncode))
    finally:
        if mutant.exists():mutant.unlink()
    report=dict(label=args.label,baseline=baseline.stdout,mutations_detected=results,recursive_rng_index=recursive,
                inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in (corpus,trace,diagnostic,choice)},
                checker_sha256=digest(ROOT/'build/check-loop-prefix'),script_sha256=digest(ROOT/'tools/runtime_probe/check_loop_continuation_guards.py'))
    (ROOT/'research/experiments'/f'{args.label}-guards.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f'continuation guards: {len(results)}/{len(results)} corruptions detected; recursive RNG checked')


if __name__=='__main__':main()
