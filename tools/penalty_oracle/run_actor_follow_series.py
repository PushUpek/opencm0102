"""Repeat native acquisition and verify actor, recursion, helper and sequence ports."""
import json, re, struct, subprocess, sys
from pathlib import Path
from run import ROOT, CC, ODIN, WINE, TARGET, digest, run

def win(p): return 'Z:'+str(p).replace('/', '\\')
def u(b,p): return struct.unpack_from('<I',b,p)[0]

def mutations(b,kind):
    if kind=='angle': return {'angle':12+542+0x19a,'random':12+52,'draw-count':12+64,'RNG-site':12+1804,'RNG-result':12+1812,'RNG-before':12+1816,'RNG-after':12+1828}
    if kind=='actor': return {f'result-{j}':12+j*4 for j in range(16,23)}|{'date':12+2346}
    if kind=='follow': return {'boundary':12+23*4,'random':12+80,'world':12+68160+0x8eab,'helper-count':12+133700}
    if kind=='carrier':
        result=3344+32+1048576+768
        em=result+56+768+892+17848+32
        out={'result':result,'comment':em+4146,'queue':em+4146+20}
        p=3344
        for _ in range(422):
            result=p+32+1048576+768;em=result+56+768+892+17848+32
            if u(b,em+3986)in (0x70fc7b,0x70ff2c):out.setdefault('world',em+21270+0x8eab)
            if u(b,em+21206)!=0 and u(b,em+4146)!=0:
                out.setdefault('angle-return-world',em+21270+0x8eab)
                out.setdefault('angle-return-PRNG',result+16)
                out.setdefault('angle-return-cleanup',em+21206+24)
                out.setdefault('angle-return-RET4',em+3982+72)
            p=em+86806+u(b,result+28)*44
        assert 'world' in out and 'angle-return-RET4' in out
        return out
    return {'random':16+19*4,'boundary':16+23*4,'queue':16+96+65536+11628}

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    from prepare_commentary_actor import prepare as actor
    from prepare_commentary_actor_run import prepare as actor_run
    from prepare_commentary_sequence import prepare as sequence
    from prepare_action_follow_helpers import prepare as follow
    from prepare_decision_carrier import prepare as carrier
    actor();actor_run();sequence();follow();carrier()
    specs=[
      ('commentary-actor','tools/penalty_oracle/commentary_actor.c','tools/check_commentary_actor','actor'),
      ('commentary-actor-run','build/commentary_actor_run.c','tools/check_commentary_actor_run','run'),
      ('action-follow-helpers','build/action_follow_helpers.c','tools/check_action_follow_helpers','follow'),
      ('decision-execution-carrier','tools/penalty_oracle/decision_execution_carrier.c','build/check_decision_execution_carrier_sources','carrier'),
      ('commentary-sequence','build/commentary_sequence.c','tools/check_commentary_sequence','sequence'),
      ('action-carrier-angle','tools/penalty_oracle/action_carrier_angle.c','tools/check_action_carrier_angle','angle')]
    reports=[]
    for name,source,package,kind in specs:
        if sys.argv[1:] and name not in sys.argv[1:]:continue
        print('start',name,flush=True)
        exe=ROOT/'build'/f'{name}-retry-oracle.exe';check=ROOT/'build'/f'check-{name}-retry'
        run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Itools/penalty_oracle','-Ibuild','-Wl,--disable-dynamicbase',source,'-o',str(exe)])
        opts=['-o:none','-extra-linker-flags:-Wl,-stack_size,0x4000000'] if kind=='carrier' else ['-o:speed']
        run([ODIN,'build',package,*opts,'-out:'+str(check)])
        corpus=ROOT/'build'/f'{name}-retry-original.bin';repeat=ROOT/'build'/f'{name}-retry-repeat.bin'
        for p in (corpus,repeat):run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(p)])
        assert digest(corpus)==digest(repeat),name
        repeat.unlink()
        cmd=[str(check),str(corpus),str(ROOT/'build/random-table.bin')]+(['execute'] if kind=='carrier' else [])
        result=run(cmd)[0];assert 'mismatches=0' in result
        b=bytearray(corpus.read_bytes());mut=ROOT/'build/actor-follow-mutant.bin';detected=[]
        for label,at in mutations(b,kind).items():
            b[at]^=1;mut.write_bytes(b);b[at]^=1
            bad=subprocess.run([cmd[0],str(mut),*cmd[2:]],cwd=ROOT,capture_output=True)
            assert bad.returncode!=0,(name,label,at)
            detected.append(label)
        mut.unlink(missing_ok=True)
        sources=[Path(__file__),ROOT/source]
        for directory in ('src/sim/geometry','src/sim/random','src/sim/numeric','src/legacy/date','tools/penalty_oracle'):
            sources.extend(p for p in (ROOT/directory).glob('*') if p.suffix in ('.odin','.py','.c','.inc'))
        sources.extend((ROOT/package).glob('*.odin'))
        stats={k:int(v) for k,v in re.findall(r'(\w+)=(\d+)',result)}
        if kind=='carrier':
            p=3344;boundaries={};cleanup=free_events=new_cleanup=0
            for _ in range(422):
                result_at=p+32+1048576+768;em=result_at+56+768+892+17848+32
                key=hex(u(b,em+3986));boundaries[key]=boundaries.get(key,0)+1
                cleanup+=u(b,em+21206)!=0;free_events+=u(b,em+21206+28);new_cleanup+=u(b,em+21206)!=0 and u(b,em+4146)!=0
                p=em+86806+u(b,result_at+28)*44
            assert p==len(b)
            stats.update(cleanup_cases=cleanup,owned_free_events=free_events,carrier_cleanup_cases=new_cleanup)
        report=dict(target_sha256=TARGET,scope=kind,checker_output=result,repeat_identical=True,mutations_detected=len(detected),mutation_classes=detected,corpus_sha256=digest(corpus),table_sha256=digest(ROOT/'build/random-table.bin'),sources_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},native_executable_sha256=digest(exe),statistics=stats)
        if kind=='carrier':report['boundaries']=boundaries
        path=ROOT/'research/experiments'/f'{name}-retry-result.json';path.write_text(json.dumps(report,indent=2)+'\n');reports.append(path)
        print(name,result,'mutations',len(detected),flush=True)
    reports=[ROOT/'research/experiments'/f'{name}-retry-result.json'for name,_,_,_ in specs if (ROOT/'research/experiments'/f'{name}-retry-result.json').exists()]
    summary=dict(target_sha256=TARGET,reports_sha256={str(p.relative_to(ROOT)):digest(p) for p in reports},limitations=['Controlled input domains; no complete match equivalence.','Carrier dispatcher closes angle-return paths; ball70FC7B and optional performance-comment70FF2C remain explicit boundaries.','Persistent sequence covers commentary, not complete decision selection.'])
    (ROOT/'research/experiments/actor-follow-retry-series.json').write_text(json.dumps(summary,indent=2)+'\n')

if __name__=='__main__':main()
