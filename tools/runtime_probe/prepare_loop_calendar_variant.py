#!/usr/bin/env python3
"""Explicit composite: old held root plus a separately preserved later calendar read."""
import argparse,json,shutil,struct
from run import ROOT,digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source',default='loop-restart-live-20261028c')
    parser.add_argument('--label',default='loop-restart-live-20261028c-calendar-later-20261029')
    parser.add_argument('--read',default='research/experiments/restart-calendar-live-20261029-raw.json')
    args=parser.parse_args();assert args.source.replace('-','').isalnum() and args.label.replace('-','').isalnum()
    prefix=ROOT/'build'/args.source;target=ROOT/'build'/args.label
    before=json.loads(prefix.with_suffix('.input.json').read_text());later=json.loads((ROOT/args.read).read_text())
    assert later['stable_reread'] and all(later['source_rows_identical'].values()) and later['source_label']==args.source
    existing=before['records']+before.get('readonly_records',[])
    for row in later['records'][:-1]:
        assert any(r['address']==row['address'] and r['size']==row['size'] and r['hex']==row['hex'] for r in existing)
    row=later['records'][-1];assert row['label']=='restart-calendar-row-15'
    header=next(r for r in existing if r['label']=='choice-calendar-header-0');base,count=struct.unpack('<II',bytes.fromhex(header['hex']))
    assert count==16 and row['address']==base+15*0xa6ef+0x9a01 and row['size']==0xd1
    before['readonly_records'].append(row)
    before['provenance']=dict(kind='controlled composite: earlier held root plus later stable calendar row',source=args.source,source_input_sha256=digest(prefix.with_suffix('.input.json')),later_capture=args.read,later_capture_sha256=digest(ROOT/args.read),limitation='Calendar row was not measured simultaneously with the old root. No new live-root or G2/G3 acceptance.')
    def write(suffix,data):
        path=target.with_suffix('.'+suffix)
        assert not path.is_symlink() and (not path.exists() or path.read_bytes()==data), ('Preserve differing local variant',path)
        path.write_bytes(data)
    write('input.json',(json.dumps(before,separators=(',',':'))+'\n').encode())
    for suffix in ['output.json','jsonl','choice.json','table.bin']:write(suffix,prefix.with_suffix('.'+suffix).read_bytes())
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());identity['composite_source']=before['provenance']
    write('identity.json',(json.dumps(identity,indent=2)+'\n').encode())
    write('cleanup.json',(json.dumps(dict(restored=[],controlled_composite=True,source_live_cleanup_sha256=digest(prefix.with_suffix('.cleanup.json'))),indent=2)+'\n').encode())
    write('capture.json',(ROOT/args.read).read_bytes());print(args.label)


if __name__=='__main__':main()
