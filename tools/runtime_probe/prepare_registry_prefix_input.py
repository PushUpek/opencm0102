#!/usr/bin/env python3
"""Retain a captured initial registry without an unrelated later terminal list."""
import argparse
import json
import struct
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    stem=ROOT/'build'/args.label
    source=stem.with_suffix('.registry.bin')
    raw=source.read_bytes()
    magic,size=struct.unpack_from('<II',raw)
    assert magic==0x31474552 and 12<=size<=len(raw)-8
    initial=raw[:8+size]
    destination=stem.with_suffix('.registry-input.bin')
    assert not destination.exists() or destination.read_bytes()==initial
    destination.write_bytes(initial)
    report=dict(source=str(source.relative_to(ROOT)),source_sha256=digest(source),
                output=str(destination.relative_to(ROOT)),output_sha256=digest(destination),
                initial_bytes=size,source_script_sha256=digest(ROOT/'tools/runtime_probe/prepare_registry_prefix_input.py'),
                scope='Exact captured initial event-list packet only. Later final registry belongs to the complete recorded window and cannot be used as the expected end of a shorter prefix. No intermediate final registry is supplied or asserted.')
    (ROOT/'research/experiments'/(args.label+'-registry-prefix-input.json')).write_text(json.dumps(report,indent=2)+'\n')
    print('captured initial registry bytes',size,'terminal comparison omitted')


if __name__=='__main__':main()
