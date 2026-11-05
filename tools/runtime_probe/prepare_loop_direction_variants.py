#!/usr/bin/env python3
"""Add explicitly controlled context inputs to V3; never label them live reads."""
import argparse,json,shutil,struct
from run import ROOT,digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source')
    parser.add_argument('mode',choices=['null','same-club','other-club'])
    parser.add_argument('--club-count',required=True,type=int,help='Explicit controlled input, not a V3 observation')
    args=parser.parse_args()
    assert 127<=args.club_count<=100000
    assert args.source.replace('-','').isalnum()
    before=ROOT/'build'/args.source;label=args.source+'-direction-'+args.mode;out=ROOT/'build'/label
    assert not out.with_suffix('.input.json').exists(), 'Preserve existing input'
    bundle=json.loads(before.with_suffix('.input.json').read_text())
    assert not any(r['label'].startswith('direction-') for r in bundle['records'])
    rows=bundle['records'];readonly=bundle['readonly_records']
    meta=next(r for r in rows if r['label']=='meta')
    club=struct.unpack_from('<I',bytes.fromhex(meta['hex']),0x14)[0];assert club
    def captured(address,size):
        for r in rows+readonly:
            if r['address']<=address and address+size<=r['address']+r['size']:
                b=bytes.fromhex(r['hex']);return b[address-r['address']:address-r['address']+size]
        raise AssertionError(('Missing previously captured dependency',hex(address),size))
    count=struct.pack('<I',args.club_count)
    context_address=0x18000000
    assert all(not(r['address']<context_address+8 and context_address<r['address']+r['size']) for r in rows+readonly)
    def row(name,address,data):return dict(label=name,address=address,size=len(data),hex=data.hex())
    additions=[row('direction-human-global',0xae2c74,struct.pack('<I',0 if args.mode=='null' else context_address)),row('direction-club-count',0xae2378,count),row('direction-fixture-club',club,captured(club,4))]
    if args.mode!='null':
        other=next(r['address'] for r in rows if r['label'] in ['club-0','club-1'] and r['address']!=club)
        additions.append(row('direction-human-context',context_address,struct.pack('<II',0,club if args.mode=='same-club' else other)))
    rows+=additions
    bundle['provenance']=dict(kind='controlled synthetic dependency extension of paused V3',reference_label=args.source,reference_input_sha256=digest(before.with_suffix('.input.json')),context_mode=args.mode,club_count=args.club_count,method='Unchanged V3 match/PRNG. Human global/context and club count explicitly constructed; fixture club bytes copied from already captured raw records. Not a new live capture.')
    out.with_suffix('.input.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n')
    for suffix in ['choice.json','table.bin']:shutil.copyfile(before.with_suffix('.'+suffix),out.with_suffix('.'+suffix))
    out.with_suffix('.identity.json').write_text(json.dumps(dict(synthetic=True,source_label=args.source,direction_context_mode=args.mode),indent=2)+'\n')
    out.with_suffix('.cleanup.json').write_text(json.dumps(dict(debugger_attached=False,restored=[],method='Offline controlled input construction; no game process modified'))+'\n')
    out.with_suffix('.jsonl').write_text(json.dumps(dict(event='finished',error=0,draws=0))+'\n')
    print(label)


if __name__=='__main__':main()
