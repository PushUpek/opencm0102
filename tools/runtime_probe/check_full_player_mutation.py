#!/usr/bin/env python3
"""Check that the isolated full-player comparator detects a changed record byte."""
import argparse
import json
import subprocess
import struct
from pathlib import Path
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--revision',default='')
    parser.add_argument('--derived-context',type=Path)
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    assert not args.revision or args.revision.replace('-','').isalnum()
    artifact=args.label+('-'+args.revision if args.revision else '')
    stem=ROOT/'build'/args.label
    baseline=json.loads((ROOT/'research/experiments'/(artifact+'-full-player-comparison.json')).read_text())
    assert baseline['matched_samples']>=2 and baseline['first_difference'] is None
    packet=ROOT/'build'/(artifact+'-normalized-players.bin')
    raw=packet.read_bytes()
    assert digest(packet)==baseline['inputs_sha256'][str(packet.relative_to(ROOT))]
    changed=bytearray(raw)
    offset=40*446+0x35
    changed[offset]^=1
    corpus=stem.with_suffix('.corpus.bin')
    if args.derived_context:
        manifest=args.derived_context.resolve();derived=json.loads(manifest.read_text())
        assert derived['label']==args.label and baseline['inputs_sha256'][str(manifest.relative_to(ROOT))]==digest(manifest)
        for group in ['inputs_sha256','outputs_sha256']:
            for name,expected in derived[group].items():assert digest(ROOT/name)==expected
        corpus=stem.with_suffix('.coach'+str(derived['capability'])+'.corpus.bin')
        assert baseline['inputs_sha256'][str(corpus.relative_to(ROOT))]==digest(corpus)
    command=[str(ROOT/'build'/(artifact+'-full-player-checker')),str(corpus),str(ROOT/'build/random-table.bin')]
    support=struct.unpack_from('<I',corpus.read_bytes(),48+0xFF324)[0]
    refresh=f'loop-refresh-v{support}.json' if support>=111 else 'loop-refresh.json'
    command += [str(stem.with_suffix('.'+s)) for s in ['rng.bin','dispatch.bin','series-choice.json','series.bin','registry.bin','display-input.bin',refresh]]
    if not stem.with_suffix('.display-input.bin').exists():command[8]=''
    dump=ROOT/'build'/(artifact+'-first-port-players.bin')
    assert not dump.exists(), 'Preserve an existing actual difference dump'
    try:
        packet.write_bytes(changed)
        result=subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
    finally:
        packet.write_bytes(raw)
    assert digest(packet)==baseline['inputs_sha256'][str(packet.relative_to(ROOT))]
    assert result.returncode==3 and 'full-player difference sample=1 player=0 field=035' in result.stderr
    dump.rename(ROOT/'build'/(artifact+'-mutation-port-players.bin'))
    report=dict(label=args.label,byte_offset=offset,expected_exit=3,exit=result.returncode,
                stdout=result.stdout,stderr=result.stderr,baseline_packet_restored=True,source_sha256=digest(ROOT/'tools/runtime_probe/check_full_player_mutation.py'),
                scope='One bit changed temporarily in a derived comparison packet; raw capture preserved and baseline packet restored. The baseline comparison had no full player difference through its documented samples.')
    (ROOT/'research/experiments'/(artifact+'-full-player-mutation.json')).write_text(json.dumps(report,indent=2)+'\n')
    print('full-player mutation detected, derived baseline restored')


if __name__=='__main__':main()
