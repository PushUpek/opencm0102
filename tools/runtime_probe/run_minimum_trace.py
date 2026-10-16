#!/usr/bin/env python3
"""Validate and attach a bounded original minimum-distance tracer."""
import argparse,json,subprocess
from datetime import datetime,timezone
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT,TARGET,WINE,CC,digest,run

POINTS=(0x6c3950,0x71106e,0x6f2e0b,0x6f341a,0x6f34a7,0x715b63)

def st0_float32_bits(hex_value):
    """Exact conversion for the zero/normal float32 values returned by this helper."""
    raw=bytes.fromhex(hex_value);assert len(raw)==10
    mantissa=int.from_bytes(raw[:8],'little');sign_exp=int.from_bytes(raw[8:],'little')
    sign,exponent=sign_exp>>15,sign_exp&0x7fff
    if mantissa==0 and exponent==0:return sign<<31
    power=exponent-16383
    assert -126<=power<=127 and mantissa>>63==1 and mantissa&((1<<40)-1)==0, 'ST0 not an exact normal float32'
    return (sign<<31)|((power+127)<<23)|((mantissa>>40)&0x7fffff)


def captured_st0_bits(row):
    # Wine fixture verifies that RegisterArea uses physical slots, indexed by TOP.
    raw=bytes.fromhex(row['registers_hex']);assert len(raw)==80
    top=(row['status']>>11)&7
    return st0_float32_bits(raw[top*10:top*10+10].hex())


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--self-test',action='store_true')
    parser.add_argument('--label',default='minimum-live-01')
    parser.add_argument('--calls',type=int,default=100)
    args=parser.parse_args();assert args.label.replace('-','').isalnum() and 1<=args.calls<=1000
    exe=ROOT/'build/trace_minimum.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase',
         '-Wl,--no-insert-timestamp','tools/runtime_probe/trace_minimum.c','-lpsapi','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    sources=['tools/runtime_probe/trace_minimum.c','tools/runtime_probe/run_minimum_trace.py','tools/runtime_probe/main.c']
    hashes={p:digest(ROOT/p) for p in sources};test_path=ROOT/'research/experiments/minimum-tracer-self-test.json'
    if args.self_test:
        path=ROOT/'build/minimum-fixture-verified.jsonl';run(wine+[str(exe),'--self-test',win(path)])
        rows=[json.loads(x) for x in path.read_text().splitlines()]
        entries=[r for r in rows if r['event']=='selection_entry'];exits=[r for r in rows if r['event']=='selection_exit']
        assert [r['call'] for r in entries]==[r['call'] for r in exits]==list(range(16))
        assert len({r['return'] for r in entries})==2
        assert {(r['status']>>11)&7 for r in exits}=={6,7}
        assert [captured_st0_bits(r) for r in exits]==[0,0x459c4000,0x3fb47ae1,0x4159999a]*4
        assert all(r['cw']==0x27f for r in rows if 'cw' in r)
        assert rows[-1]==dict(event='finished',error=0,completed=16,exit_code=0)
        test_path.write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),
            calls=16,dynamic_returns=2,observed_top=[6,7],register_layout="Wine physical slots indexed by TOP, verified on fixture",result_bits=[0,0x459c4000,0x3fb47ae1,0x4159999a]*4,child_exit=0,sources_sha256=hashes,
            exe_sha256=digest(exe),trace_sha256=digest(path)),indent=2)+'\n')
        print('minimum fixture: 16 calls, 2 dynamic returns, ST0 float32 bits, x87=027F, child_exit=0');return
    tested=json.loads(test_path.read_text());assert tested['sources_sha256']==hashes and tested['exe_sha256']==digest(exe)
    for p in ('game/cm0102.exe','build/runtime-game/cm0102.exe'):assert digest(ROOT/p)==TARGET
    probe=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe,'cm-analysis')
    prefix=ROOT/'build'/args.label;trace=prefix.with_suffix('.jsonl');arm=prefix.with_suffix('.arm')
    assert not trace.exists() and not arm.exists()
    reader=Reader(wine,probe['pid']);plan=[(f'point_{i}',a,1) for i,a in enumerate(POINTS)]
    before=reader.read(plan);assert before[0]['hex']=='51'
    prefix.with_suffix('.identity.json').write_text(json.dumps(dict(date=datetime.now(timezone.utc).isoformat(),
        probe=probe,target_sha256=TARGET,sources_sha256=hashes,exe_sha256=digest(exe),
        instruction_bytes_before=before,calls_limit=args.calls),indent=2)+'\n')
    print(f'Attaching unarmed; arm only after ordinary match phase is verified: {arm}',flush=True)
    subprocess.run(wine+[str(exe),'--attach-minimum',str(probe['pid']),str(probe['threads'][0]['tid']),win(arm),win(trace),str(args.calls),'confirmed-isolated-copy'],check=True)
    after=reader.read(plan);assert before==after
    probe_after=json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert probe_after['pid']==probe['pid'] and isolated_paths(probe_after,'cm-analysis')
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(probe=probe_after,restored_instructions=after),indent=2)+'\n')
    print('minimum detached; six instruction sites restored')

if __name__=='__main__':main()
