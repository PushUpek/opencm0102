#!/usr/bin/env python3
"""Diagnose the first full player-record difference using an isolated checker copy."""
import argparse
import hashlib
import json
import re
import shutil
import struct
import subprocess
from pathlib import Path
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--revision',default='',help='Separate diagnostic source and report version')
    parser.add_argument('--repeat',action='store_true',help='Reuse only a verified identical isolated source copy')
    parser.add_argument('--derived-context',type=Path,help='Verified opt-in context manifest; preserve the canonical corpus')
    parser.add_argument('--replay-window',type=Path,help='Verified prefix-window manifest; keep the identical entry arena and compare only its recorded roots')
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    stem=ROOT/'build'/args.label
    assert not args.revision or args.revision.replace('-','').isalnum()
    artifact=args.label+('-'+args.revision if args.revision else '')
    scenario_path=ROOT/'research/experiments'/(args.label+'-scenario.json')
    scenario=json.loads(scenario_path.read_text())
    source=json.loads(stem.with_suffix('.input.json').read_text())
    for suffix in ['input.json','jsonl']:
        path=stem.with_suffix('.'+suffix)
        assert scenario['source_sha256'][str(path.relative_to(ROOT))]==digest(path)
    assert scenario['corpus_sha256']==digest(stem.with_suffix('.corpus.bin'))
    replay_corpus=stem.with_suffix('.corpus.bin')
    derived_manifest=None
    window_manifest=None
    window_paths={}
    if args.derived_context:
        derived_manifest=args.derived_context.resolve()
        derived=json.loads(derived_manifest.read_text())
        assert derived['label']==args.label
        for key in ('inputs_sha256','outputs_sha256'):
            for name,expected in derived[key].items():assert digest(ROOT/name)==expected
        replay_corpus=stem.with_suffix('.coach'+str(derived['capability'])+'.corpus.bin')
        assert str(replay_corpus.relative_to(ROOT)) in derived['outputs_sha256']
    if args.replay_window:
        window_manifest=args.replay_window.resolve()
        window=json.loads(window_manifest.read_text())
        assert window['source_label']==args.label and 1<=window['roots']<=1200
        for key in ('source_sha256','output_sha256'):
            for name,expected in window[key].items():assert digest(ROOT/name)==expected
        for suffix in ('corpus.bin','rng.bin','series.bin'):
            paths=[ROOT/name for name in window['output_sha256'] if name.endswith('.'+suffix)]
            assert len(paths)==1
            window_paths[suffix]=paths[0]
        assert window_paths['corpus.bin'].read_bytes()[48:]==replay_corpus.read_bytes()[48:], 'Window must preserve the complete initial arena'
        replay_corpus=window_paths['corpus.bin']
    base=source['entry']['match']
    pointers=[p-0x4796 for p in scenario['pointer_fields'] if 0x4796<=p<0x4796+40*446]
    mapping={int(k):0x20000000+v for k,v in scenario['external_locations'].items()}
    samples=[]
    for line in stem.with_suffix('.jsonl').open():
        if '"players"' not in line:continue
        event=json.loads(line)
        raw=bytearray.fromhex(event['players'])
        assert len(raw)==40*446
        for at in pointers:
            value,=struct.unpack_from('<I',raw,at)
            normalized=0x20000000+value-base if base<=value<base+65536 else mapping.get(value,value)
            struct.pack_into('<I',raw,at,normalized)
        samples.append(bytes(raw))
    corpus=replay_corpus.read_bytes()
    assert samples[0]==corpus[48+0x4796:48+0x4796+40*446], 'entry pointer normalization differs'
    packet=ROOT/'build'/(artifact+'-normalized-players.bin')
    packet.write_bytes(b''.join(samples))
    sandbox=ROOT/'build'/(artifact+'-player-diagnostic')
    if sandbox.exists():
        assert args.repeat, 'Preserve earlier diagnostic source copy; use --repeat for identical sources'
        for path in (ROOT/'src').rglob('*.odin'):
            assert digest(path)==digest(sandbox/path.relative_to(ROOT)), 'Simulator sources changed'
    else:
        shutil.copytree(ROOT/'src',sandbox/'src')
        shutil.copytree(ROOT/'tools/check_loop_prefix',sandbox/'tools/check_loop_prefix')
    path=sandbox/'tools/check_loop_prefix/main.odin'
    code=(ROOT/'tools/check_loop_prefix/main.odin').read_text()
    code=code.replace('live_physical_samples: int','live_physical_samples: int\nfull_player_samples: []u8')
    load='''\n    full_raw, full_err := os.read_entire_file("PACKET", context.allocator)
    if full_err != nil {os.exit(2)}
    full_player_samples = full_raw
    defer delete(full_raw)
'''.replace('PACKET',str(packet))
    code=code.replace('main :: proc() {','main :: proc() {'+load)
    probe='''
        full_at:=live_physical_samples*40*m.STRIDE
        if full_at+40*m.STRIDE>len(full_player_samples){return false}
        for j in 0..<40*m.STRIDE {
            value:=a[m.PLAYERS+j];wanted:=full_player_samples[full_at+j]
            if value!=wanted {
                fmt.eprintf("full-player difference sample=%d player=%d field=%03X port=%d native=%d\\n",live_physical_samples,j/m.STRIDE,j%m.STRIDE,value,wanted)
                _=os.write_entire_file("DUMP",a[m.PLAYERS:m.PLAYERS+40*m.STRIDE])
                return false
            }
        }
'''.replace('DUMP',str(ROOT/'build'/(artifact+'-first-port-players.bin')))
    code=code.replace('    if live_physical_diagnostics {\n        offset:=','    if live_physical_diagnostics {\n'+probe+'        offset:=')
    if args.repeat:assert path.read_text()==code, 'Diagnostic source changed'
    else:path.write_text(code)
    checker=ROOT/'build'/(artifact+'-full-player-checker')
    built=subprocess.run(['/opt/homebrew/bin/odin','build',str(path.parent),'-o:speed','-out:'+str(checker),'-extra-linker-flags:-Wl,-stack_size,0x4000000'],cwd=ROOT,capture_output=True,text=True)
    assert built.returncode==0,built.stderr
    command=[str(checker),str(replay_corpus),str(ROOT/'build/random-table.bin')]
    support=struct.unpack_from('<I',corpus,48+0xFF324)[0]
    refresh=f'loop-refresh-v{support}.json' if support>=111 else 'loop-refresh.json'
    command += [str(stem.with_suffix('.'+s)) for s in ['rng.bin','dispatch.bin','series-choice.json','series.bin','registry.bin','display-input.bin',refresh]]
    if window_paths:
        command[3]=str(window_paths['rng.bin'])
        command[6]=str(window_paths['series.bin'])
        # A shorter window has no captured exit registry. Keep exactly the
        #original entry packet rather than comparing with the later FT registry.
        registry=stem.with_suffix('.registry.bin').read_bytes()
        split=8+struct.unpack_from('<I',registry,4)[0]
        registry_input=stem.with_suffix('.registry-input.bin')
        assert registry_input.read_bytes()==registry[:split]
        command[7]=str(registry_input)
    if not stem.with_suffix('.display-input.bin').exists():command[8]=''
    p=subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
    match=re.search(r'full-player difference sample=(\d+) player=(\d+) field=([0-9A-F]+) port=(\d+) native=(\d+)',p.stderr)
    difference=None
    if match:
        sample,player,field,port,native=match.groups()
        difference=dict(sample=int(sample),root=int(sample)//2,returned=bool(int(sample)%2),player=int(player),field=field,port=int(port),native=int(native))
    counts=re.findall(r'live-physical samples (\d+)',p.stdout)
    matched_samples=int(counts[-1]) if counts else 0
    inputs=[stem.with_suffix('.jsonl'),stem.with_suffix('.input.json'),stem.with_suffix('.corpus.bin'),scenario_path,packet]
    if derived_manifest:inputs += [derived_manifest,replay_corpus,stem.with_suffix('.'+refresh)]
    if window_manifest:inputs += [window_manifest,*window_paths.values(),registry_input,stem.with_suffix('.registry.bin')]
    report=dict(label=args.label,samples=len(samples),bytes_per_sample=40*446,first_difference=difference,matched_samples=matched_samples,exit=p.returncode,
                stdout=p.stdout,stderr=p.stderr,checker_sha256=digest(checker),diagnostic_source_sha256=digest(path),
                inputs_sha256={str(f.relative_to(ROOT)):digest(f) for f in inputs},source_sha256=digest(Path(__file__)),
                scope='Unchanged simulator source copied into an isolated diagnostic build. Additional complete player checks use only the preparation manifest typed pointer normalization. No pointer guessing, state correction, native branch input or G2 closure.')
    (ROOT/'research/experiments'/(artifact+'-full-player-comparison.json')).write_text(json.dumps(report,indent=2)+'\n')
    print('matched_full_player_samples',matched_samples,'first_difference',difference,'exit',p.returncode)


if __name__=='__main__':main()
