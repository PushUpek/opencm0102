"""Acquire continuous original x86 pipeline; replay final direction and caller tables."""
import json, struct, subprocess
from datetime import datetime, timezone
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,run,digest
from prepare_decision_post_direction import prepare


def parse(raw):
    assert struct.unpack_from('<4I',raw)==(0x44504344,422,768,44)
    pos=3344;cases=[]
    for k in range(422):
        start=pos;assert struct.unpack_from('<I',raw,pos)[0]==k
        arena=pos+32;result=arena+1048576+768
        values=struct.unpack_from('<14I',raw,result)
        world=result+56+768+892;em=world+17848+32;draw=em+4146
        cases.append(dict(arena=arena,em=em,world=world,draw=draw,count=values[7]))
        pos=draw+values[7]*44
    assert pos==len(raw);return cases


def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    package=prepare();stem='decision-execution-post-direction';exe=ROOT/'build'/f'{stem}-oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_execution_post_direction.c','-o',str(exe)])
    paths=[ROOT/'build'/f'{stem}-{v}.bin' for v in ('original','repeat')]
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),'Z:'+str(ROOT/'game/cm0102.exe'),'Z:'+str(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes(),'repeat differs'
    cases=parse(raw);checker=ROOT/'build/check_decision_execution_post_direction'
    run([ODIN,'build',str(package),'-o:none','-extra-linker-flags:-Wl,-stack_size,0x4000000',f'-out:{checker}'])
    args=[str(ROOT/'build/random-table.bin'),'execute'];output,_=run([str(checker),str(paths[0]),*args]);print(output,flush=True)
    tests={};sites=Counter();branches=Counter()
    get=lambda off:struct.unpack_from('<I',raw,off)[0]
    for k,c in enumerate(cases):
        em=c['em'];hx=em+4058;px=em+3982;dx=em+4090
        active=get(c['arena']+0xf5b2)!=0
        branches['active_contexts']+=active
        branches['active_direction_calls']+=active and get(hx)!=0
        branches['direction_calls']+=get(hx)
        branches[f'boundary_{get(px+4):08X}']+=1
        if get(hx):
            for n in (0,3,4,5,6,7):tests.setdefault(f'helper_{n}',hx+n*4)
            if get(hx+12):tests.setdefault('frame28',dx+44)
            tests.setdefault('frame1c',dx+48)
            tests.setdefault('final_balance',hx+28)
        if get(px):
            for n in (0,1,2,3,4,5,7,8,17):tests.setdefault(f'post_{n}',px+n*4)
            argc=get(dx)
            tests.setdefault('extra_argc',dx)
            for n in range(argc):tests.setdefault(f'args_{argc}_{n}',dx+4+n*4 if argc>7 else px+40+n*4)
        for j in range(c['count']):
            off=c['draw']+j*44;site=get(off)
            if not sites[f'{site:08X}']:
                for n in range(11):tests[f'RNG_{site:08X}_{n}']=off+n*4
            sites[f'{site:08X}']+=1
    assert branches['active_direction_calls']>0
    bad=ROOT/'build'/f'{stem}-mutated.bin';bad.write_bytes(raw)
    for name,off in tests.items():
        with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
        p=subprocess.run([str(checker),str(bad),*args],capture_output=True,text=True)
        with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
        assert p.returncode==3,(name,p.returncode,p.stdout,p.stderr)
    sources=[p for folder in ('src/sim','tools/penalty_oracle','tools/check_decision_execution_post_direction') for p in (ROOT/folder).rglob('*') if p.is_file() and p.suffix in ('.odin','.py','.c','.inc')]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=422,mismatches=0,RNG_events=sum(sites.values()),RNG_sites=dict(sites),branches=dict(branches),repeat_identical=True,baseline_observer_identical=True,checker_output=output,mutations_detected=list(tests),corpus_sha256=digest(paths[0]),oracle_sha256=digest(exe),sources_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},limitations=['Constructed continuous raw input, not a live trace.','Reference referee pointer null; isolated complete-helper corpus covers referee dependencies separately.','Explicit stops before commentary and later action helpers. Dispatcher cleanup and full match remain open.'])
    (ROOT/'research/experiments'/f'{stem}-result.json').write_text(json.dumps(report,indent=2)+'\n');bad.unlink();paths[1].unlink()
    print(json.dumps(dict(branches=branches,mutations=len(tests))),flush=True)

if __name__=='__main__':main()
