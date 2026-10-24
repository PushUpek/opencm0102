"""Repeat original x86 corpora, reject corrupted observables, publish source manifests."""
import json
import re
import struct
import subprocess
from collections import Counter
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, ODIN, run, digest
from prepare_action_post_direction import prepare


def execute(kind):
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    stem=kind.replace('_','-'); exe=ROOT/'build'/f'{stem}-oracle.exe'
    source=prepare() if kind=='action_post_direction' else ROOT/'tools/penalty_oracle'/f'{kind}.c'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-unused-variable','-Wno-misleading-indentation','-Itools/penalty_oracle','-Wl,--image-base,0x10000000',str(source),'-o',str(exe)])
    paths=[ROOT/'build'/f'{stem}-{name}.bin' for name in ('original','repeat')]
    for path in paths:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),'Z:'+str(ROOT/'game/cm0102.exe'),'Z:'+str(path)])
    raw=paths[0].read_bytes(); assert raw==paths[1].read_bytes(), 'repeat differs'
    checker=ROOT/'build'/f'check_{kind}'
    run([ODIN,'build',f'tools/check_{kind}','-o:speed',f'-out:{checker}'])
    args=[str(ROOT/'build/random-table.bin')] if kind!='action_direction_power' else []
    output,_=run([str(checker),str(paths[0]),*args]); print(output,flush=True)
    magic,count,size=struct.unpack_from('<3I',raw); assert len(raw)==12+count*size
    tests={}; sites=Counter(); branches=Counter(); rows=[memoryview(raw)[12+j*size:12+(j+1)*size] for j in range(count)]
    def add(name,j,offset): tests[name]=12+j*size+offset
    def get(b,n):return struct.unpack_from('<I',b,n*4)[0]
    if kind=='action_direction_power':
        assert (magic,count,size)==(0x31574441,3072,24)
        for n in (0,1,25,127):
            for pc in (24,53,64):
                j=next(j for j,b in enumerate(rows) if get(b,0)==n and get(b,3)==pc)
                add(f'power_{n}_PC{pc}',j,20)
        limitation=['Nonnegative signed staff5C 0..127, round-to-nearest PC24/53/64; consumed integer, not arbitrary power inputs.']
    else:
        full=kind=='action_direction_complete'
        assert (magic,count,size)==((0x31434441,98304,2560) if full else (0x31445041,24576,2624))
        draw_word,trace,after=(29,1920,1028) if full else (36,1984,1092)
        observed=(21,22,23,24,25,26,27,28,29,31,32,33) if full else (20,21,22,23,24,25,27,28,29,31,32,33,34,35,36,46,47,48,49)
        for n in observed:
            j=next((j for j,b in enumerate(rows) if get(b,n)!=0 and (full or n not in (35,46,47,48,49) or get(b,24)!=0)),None)
            if j is None:j=next((j for j,b in enumerate(rows) if full or n not in (35,46,47,48,49) or get(b,24)!=0),0)
            add(f'observable_{n}',j,n*4)
        for j,b in enumerate(rows):
            branches[f'command_{get(b,4 if full else 6)&255}']+=1
            if not full: branches[f'boundary_{get(b,23):08X}']+=1
            for d in range(get(b,draw_word)):
                off=trace+d*40;site=get(b[off:],0)
                if not sites[f'{site:08X}']:
                    for byte in range(0,40,4):add(f'RNG_{site:08X}_{byte}',j,off+byte)
                sites[f'{site:08X}']+=1
        for side in (0,1):
            for off in (0x24,0x2b,0x35,0x19c,0x1a2,0xff,0x1a6):
                j=next((j for j,b in enumerate(rows) if b[after+side*446+off]!=0),0)
                add(f'player_{side}_{off:X}',j,after+side*446+off)
        if not full:
            for argc in (1,7,8,9):
                j=next((j for j,b in enumerate(rows) if get(b,28)==argc),None)
                if j is None:
                    branches[f'uncovered_argc_{argc}']=1
                    continue
                for n in range(argc):add(f'args_{argc}_{n}',j,(37+n)*4)
        limitation=['Constructed isolated input graph; not continuous earlier selection or live.',
                    'Full direction helper restricted to nonnegative staff5C and documented referee/numeric domain.']
        if not full:limitation+=['Stops before commentary006D6F70 and subsequent helpers006F0630/006CFCD0/006BB9A0/0070D430; no fabricated return.']
    bad=ROOT/'build'/f'{stem}-mutated.bin';bad.write_bytes(raw);detected=[]
    for name,offset in tests.items():
        with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
        p=subprocess.run([str(checker),str(bad),*args],capture_output=True,text=True)
        with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
        assert p.returncode==3,(name,p.returncode,p.stdout,p.stderr)
        detected.append(name)
    sources=[p for folder in ('src/sim/geometry','src/sim/numeric','src/sim/random') for p in (ROOT/folder).glob('*.odin')]
    sources += [p for p in (ROOT/'tools/penalty_oracle').glob('*') if p.is_file() and p.suffix in ('.c','.inc','.py')]
    sources += list((ROOT/f'tools/check_{kind}').glob('*.odin'))
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=count,mismatches=0,checker_output=output,repeat_identical=True,RNG_events=sum(sites.values()),RNG_sites=dict(sites),branches=dict(branches),mutations_detected=detected,corpus_sha256=digest(paths[0]),oracle_sha256=digest(exe),sources_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},limitations=limitation)
    (ROOT/'research/experiments'/f'{stem}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    bad.unlink();paths[1].unlink();print(f'{kind}: {len(detected)} mutations rejected',flush=True)

if __name__=='__main__':
    import sys
    for kind in sys.argv[1:] or ('action_direction_power','action_direction_complete','action_post_direction'):execute(kind)
