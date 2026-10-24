"""Repeat the original direct-commentary and dispatcher-cleanup native closures."""
import json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,run,digest


def execute(kind):
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    stem=kind.replace('_','-');exe=ROOT/'build'/f'{stem}-oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-unused-variable','-Wno-misleading-indentation','-Wl,--image-base,0x10000000',f'tools/penalty_oracle/{kind}.c','-o',str(exe)])
    paths=[ROOT/'build'/f'{stem}-{v}.bin' for v in ('original','repeat')]
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),'Z:'+str(ROOT/'game/cm0102.exe'),'Z:'+str(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes(),'repeat differs'
    magic,count,size=struct.unpack_from('<3I',raw);assert len(raw)==12+count*size
    checker=ROOT/'build'/f'check_{kind}';run([ODIN,'build',f'tools/check_{kind}','-o:speed',f'-out:{checker}'])
    args=[str(ROOT/'build/random-table.bin')] if kind=='commentary_queue' else []
    output,_=run([str(checker),str(paths[0]),*args]);print(output,flush=True)
    get=lambda off:struct.unpack_from('<I',raw,off)[0]
    tests={};branches=Counter();sites=Counter()
    for k in range(count):
        row=12+k*size
        if kind=='commentary_queue':
            assert (magic,count,size)==(0x31514d43,6144,23512)
            branches[f'code_{get(row+8):04X}']+=1
            branches['marked']+=get(row+132)
            for n in (28,29,30,31,32,33):tests.setdefault(f'output_{n}',row+n*4)
            before=row+136;after=before+0x2d6c
            for off in range(0x2d6c):
                if raw[before+off]!=raw[after+off]:tests.setdefault(f'queue_changed_{off:X}',after+off)
            for j in range(get(row+124)):
                off=row+23392+j*40;site=get(off)
                if not sites[f'{site:08X}']:
                    for n in range(10):tests[f'RNG_{site:08X}_{n}']=off+n*4
                sites[f'{site:08X}']+=1
        else:
            assert (magic,count,size)==(0x31434453,1536,128)
            branches[f'nodes_{get(row+8)}']+=1
            for n in (5,24,25,26,27,28,29,30,31):tests.setdefault(f'output_{n}',row+n*4)
            for n in range(get(row+20)):tests.setdefault(f'free_{n}',row+24+n*4)
    # Cover queue structure and changed payload classes without rechecking thousands of identical bytes.
    if kind=='commentary_queue':
        selected={k:v for k,v in tests.items() if not k.startswith('queue_changed_')}
        for k,v in tests.items():
            if k.startswith('queue_changed_'):
                off=int(k.split('_')[-1],16)
                category=f'queue_{off}' if off<0x30 else f'ring_{(off-0x30)%14}' if off<0xd8 else f'history_{(off-0x720)%14}' if off>=0x720 and off<0x2d68 else f'period_{off}'
                selected.setdefault(category,v)
        tests=selected
    bad=ROOT/'build'/f'{stem}-mutated.bin';bad.write_bytes(raw)
    for name,off in tests.items():
        with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
        p=subprocess.run([str(checker),str(bad),*args],capture_output=True,text=True)
        with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
        assert p.returncode==3,(name,p.returncode,p.stdout,p.stderr)
    sources=[p for folder in ('src/sim','tools/penalty_oracle',f'tools/check_{kind}') for p in (ROOT/folder).rglob('*') if p.is_file() and p.suffix in ('.odin','.py','.c','.inc')]
    limitations=(['Direct messages2168/211D/2133/216D/1F40/21DE only.','Match mode2, no weather filtering, no replay snapshots; other domains rejected explicitly.','Raw synthetic definition/variant data; no live commentary capture; recursive message families remain open.'] if kind=='commentary_queue' else ['Actual cleanup713CC5 and SEH/RET4 epilogue713BDE on constructed private frame, not continuous earlier dispatcher.','Owned acyclic distinct allocations, successful private-heap releases; exception unwinding and allocation failure excluded.','Portable model exposes cleanup state and AL; native oracle checks register/stack/SEH/CW/TOP restoration.'])
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=count,mismatches=0,repeat_identical=True,checker_output=output,branches=dict(branches),RNG_events=sum(sites.values()),RNG_sites=dict(sites),mutations_detected=list(tests),corpus_sha256=digest(paths[0]),oracle_sha256=digest(exe),sources_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},limitations=limitations)
    (ROOT/'research/experiments'/f'{stem}-result.json').write_text(json.dumps(report,indent=2)+'\n');bad.unlink();paths[1].unlink();print(f'{kind}: mutations={len(tests)}',flush=True)

if __name__=='__main__':
    import sys
    for kind in sys.argv[1:] or ('commentary_queue','dispatcher_cleanup'):execute(kind)
