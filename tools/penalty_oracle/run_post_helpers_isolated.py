"""Reproducible isolated original/observed/repeated x86 suffix comparisons."""
import json
import struct
import subprocess
from collections import Counter
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, ODIN, run, digest


def execute(kind):
    assert kind in ('action_direction_prefix', 'action_post_helpers')
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    stem = kind.replace('_', '-')
    exe = ROOT/'build'/f'{stem}-oracle.exe'
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-unused-variable', '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         f'tools/penalty_oracle/{kind}.c', '-o', str(exe)])
    paths = [ROOT/'build'/f'{stem}-{v}.bin' for v in ('original', 'repeat')]
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    for p in paths:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
             str(exe), win(ROOT/'game/cm0102.exe'), win(p)])
    raw = paths[0].read_bytes()
    assert raw == paths[1].read_bytes(), 'repeat differs'
    checker = ROOT/'build'/f'check_{kind}'
    run([ODIN, 'build', f'tools/check_{kind}', f'-out:{checker}'])
    table = ROOT/'build/random-table.bin'
    output, _ = run([str(checker), str(paths[0]), str(table)])
    print(output, flush=True)
    magic, count, size = struct.unpack_from('<3I', raw)
    assert count == 24576 and len(raw) == 12+count*size
    rows = [memoryview(raw)[12+j*size:12+(j+1)*size] for j in range(count)]
    get = lambda b, n: struct.unpack_from('<I', b, n*4)[0]
    tests = []

    def field(name, n, predicate=lambda b: True):
        j = next(j for j, b in enumerate(rows) if predicate(b))
        tests.append((name, 12+j*size+n*4))

    sites = Counter()
    branches = Counter()
    if kind == 'action_direction_prefix':
        assert magic == 0x31504441 and size == 268
        for n in (22, 23, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36):
            field(f'output_{n}', n)
        field('minute', 24, lambda b: get(b, 22) != 0)
        for j,b in enumerate(rows):
            branches[f'boundary_{get(b,22):08X}'] += 1
            branches['phase_resets'] += b[100:116] != b[72:88]
            for d in range(get(b,35)):
                off = 12+j*size+148+d*40
                site = struct.unpack_from('<I',raw,off)[0]
                if not sites[f'{site:08X}']:
                    tests.extend((f'{site:08X}_{v}', off+v) for v in range(0,36,4))
                sites[f'{site:08X}'] += 1
        limitations = ['Original006CFC60 wrapper and006E9820 prefix, including complete006BAB90 and three early RNG sites.',
                       'Bounded execution stops before006E996E; power, action switch and discipline suffix are not ported.',
                       'Minute is observable only at the bounded stop, not after a genuine early return.',
                       'Nonaliasing output pointers; constructed input graph, not live.']
    else:
        assert magic == 0x31485041 and size == 2280
        for n in (20,21,22,23,24,25,26,27,28,31,32,33,34,36):
            pred = (lambda b: get(b,25)>0) if n==26 else (lambda b: True)
            field(f'output_{n}', n, pred)
        field('context',29,lambda b:get(b,28)>0)
        field('direction_balance',29,lambda b:get(b,23)==0x6e996e)
        field('field14',30,lambda b:get(b,24)>0)
        field('frame24_low',35,lambda b:get(b,24)>0)
        msg = next(j for j,b in enumerate(rows) if get(b,28)==7)
        for n in range(7):tests.append((f'argument_{n}',12+msg*size+(37+n)*4))
        for name,side,off,pred in [
            ('target35',1,0x35,lambda b:get(b,25)>0),
            ('target198',1,0x198,lambda b:get(b,25)>0),
            ('target4',1,4,lambda b:get(b,25)>0),
            ('source19c',0,0x19c,lambda b:get(b,27)>0),
            ('target2b',1,0x2b,lambda b:get(b,27)>0 and get(b,4)>0),
            ('energy',0,0x1a2,lambda b:get(b,23)==0x7100ce),
            ('alias_source35',0,0x35,lambda b:get(b,3)>0 and get(b,25)>0)]:
            j=next(j for j,b in enumerate(rows) if pred(b))
            tests.append((name,12+j*size+1068+side*446+off))
        for j,b in enumerate(rows):
            branches[f'boundary_{get(b,23):08X}']+=1
            branches['alias_cases']+=bool(get(b,3))
            branches['direction_calls']+=get(b,24)
            branches['active_direction_contexts']+=get(b,2)!=0 and get(b,24)>0
            branches['role_reads']+=get(b,25)
            branches['argument_zero']+=get(b,10)==0
            branches['mode_nonzero']+=get(b,14)!=0
            if get(b,25):branches[f'role_decrement_{59 if get(b,26)&0x30 and get(b,26)&0x880 else 70}']+=1
            for d in range(get(b,36)):
                off=12+j*size+1960+d*40
                site, bound, result=struct.unpack_from('<Iii',raw,off)
                if not sites[f'{site:08X}']:
                    tests.extend((f'{site:08X}_{v}',off+v) for v in range(0,36,4))
                sites[f'{site:08X}']+=1
                if site==0x70edb7:branches[f'RNG5_{"zero" if result==0 else "nonzero"}']+=1
        assert all(branches[n]>0 for n in ['alias_cases','RNG5_zero','RNG5_nonzero','role_decrement_59','role_decrement_70','boundary_0070EEE4','boundary_0071019A','boundary_0070F8B8'])
        limitations = ['Controlled input seam0070EDA6, not a continuous earlier selection; null and active direction contexts; active paths are bounded before006E996E unless an original early return occurs.',
                       'Stops before command switches0070F85B/0070F8B8, commentary2168/211D/2133 and argument-zero continuation.',
                       'An inner direction boundary discards the private test stack without supplying a return value or continuing the caller. Only low bytes of byte-valued prepared commentary operands are part of the contract; high bytes normalized.',
                       'Selected flag/mode/BP profiles, all command and signed slot bytes sampled; not all combinations or live.',
                       'Original caller RET4 is executed; dispatcher source198 store and cleanup are outside this isolated oracle.']
    bad=ROOT/'build'/f'{stem}-mutated.bin'
    bad.write_bytes(raw)
    mutations={}
    for name,off in tests:
        with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
        p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True)
        with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
        assert p.returncode==3,(name,p.returncode,p.stdout,p.stderr)
        mutations[name]=True
    sources=[f'tools/penalty_oracle/{kind}.c','tools/penalty_oracle/action_direction_prefix.c',
             'tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc',
             'tools/penalty_oracle/run_post_helpers_isolated.py',f'tools/penalty_oracle/run_{kind}.py',
             f'tools/check_{kind}/main.odin']
    sources += [str(p.relative_to(ROOT)) for folder in ['geometry','numeric','random'] for p in (ROOT/'src/sim'/folder).glob('*.odin')]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=count,mismatches=0,
                RNG_sites=dict(sites),RNG_events=sum(sites.values()),branches=dict(branches),
                repeat_identical=True,baseline_observer_identical=True,native_ABI_CW_TOP_checked=True,
                native_write_footprint_checked=True,mutations_detected=mutations,checker_output=output,
                corpus_sha256=digest(paths[0]),oracle_sha256=digest(exe),table_sha256=digest(table),
                sources_sha256={p:digest(ROOT/p) for p in sources},limitations=limitations)
    (ROOT/'research/experiments'/f'{stem}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink()
    print(json.dumps(dict(cases=count,RNG_events=sum(sites.values()),branches=dict(branches),mutations=len(mutations))),flush=True)
