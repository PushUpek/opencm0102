#!/usr/bin/env python3
"""Opt-in137: same136 held graph with continued commentary, restarts and keeper paths."""
import argparse, hashlib, json, struct
from pathlib import Path
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    stem=ROOT/'build'/args.label
    parent=ROOT/'research/experiments'/(args.label+'-coach136-context.json')
    proof=json.loads(parent.read_text())
    for key in ('inputs_sha256','outputs_sha256'):
        for name,expected in proof[key].items():assert digest(ROOT/name)==expected
    source=stem.with_suffix('.coach136.corpus.bin');payload=source.read_bytes();arena=bytearray(payload[48:])
    assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==136
    struct.pack_into('<I',arena,0xff324,137)
    output=stem.with_suffix('.coach137.corpus.bin');encoded=payload[:48]+arena
    assert not output.exists() or output.read_bytes()==encoded
    output.write_bytes(encoded)
    old=stem.with_suffix('.loop-refresh-v136.json');context=json.loads(old.read_text())
    context['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode())
    new=stem.with_suffix('.loop-refresh-v137.json');encoded=(json.dumps(context,separators=(',',':'))+'\n').encode()
    assert not new.exists() or new.read_bytes()==encoded
    new.write_bytes(encoded)
    report=dict(label=args.label,capability=137,
                metadata='Only136 to137 in the identical held graph. All decisions, actor explanations, set-piece rankings, keeper outcomes and RNG computed by port. No supplied helper answers or final publication input. FT publication remains explicit.',
                inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in [parent,source,old]},
                outputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in [output,new]},script_sha256=digest(Path(__file__)))
    destination=ROOT/'research/experiments'/(args.label+'-coach137-context.json');encoded=json.dumps(report,indent=2)+'\n'
    assert not destination.exists() or destination.read_text()==encoded
    destination.write_text(encoded)
    print('coach137 same input graph')


if __name__=='__main__':main()
