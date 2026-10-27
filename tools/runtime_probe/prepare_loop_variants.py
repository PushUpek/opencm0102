#!/usr/bin/env python3
"""Make explicitly synthetic root-input variants; never reuse a live RNG trace."""
import argparse
import copy
import json
import shutil
import struct
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--precision',type=int,choices=[24,64])
    parser.add_argument('--carrier-turn',type=int,choices=[20,127,-128])
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    assert (args.precision is None)!=(args.carrier_turn is None)
    prefix=ROOT/'build'/args.label
    source=json.loads(prefix.with_suffix('.input.json').read_text())
    data=copy.deepcopy(source)
    change={}
    if args.precision:
        label=args.label+'-pc'+str(args.precision)
        old=data['entry']['cw'];data['entry']['cw']=(old&~0x300)|({24:0,64:3}[args.precision]<<8)
        change=dict(kind='x87 precision',before=old,after=data['entry']['cw'])
    else:
        label=args.label+'-turn'+str(args.carrier_turn).replace('-','m')
        match=b''.join(bytes.fromhex(r['hex']) for r in data['records'] if r['label'].startswith('match-'))
        pointer=struct.unpack_from('<I',match,0xf582)[0];at=pointer-data['entry']['match']+0x10c
        assert 0x4796<=at<0x8d46
        address=data['entry']['match']+at
        row=next(r for r in data['records'] if r['address']<=address<r['address']+r['size'])
        raw=bytearray.fromhex(row['hex']);offset=address-row['address'];old=raw[offset];raw[offset]=args.carrier_turn&255;row['hex']=raw.hex()
        change=dict(kind='carrier raw attribute',offset=at,before=old,after=raw[offset])
    data['provenance']=dict(kind='synthetic root-input variant',source_label=args.label,source_input_sha256=digest(prefix.with_suffix('.input.json')),change=change)
    target=ROOT/'build'/label
    expected={'.input.json':json.dumps(data,separators=(',',':'))+'\n','.jsonl':json.dumps(dict(event='finished',error=0,draws=0))+'\n'}
    for suffix,text in expected.items():
        path=target.with_suffix(suffix)
        if path.exists():assert path.read_text()==text,'Preserve differing '+str(path)
        path.write_text(text)
    for suffix in ['.identity.json','.table.bin','.cleanup.json','.choice.json']:
        source_path=prefix.with_suffix(suffix);destination=target.with_suffix(suffix)
        if source_path.exists():
            if destination.exists():assert destination.read_bytes()==source_path.read_bytes()
            shutil.copyfile(source_path,destination)
    print(label)


if __name__=='__main__':main()
