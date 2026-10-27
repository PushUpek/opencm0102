#!/usr/bin/env python3
"""Carry raw state from a validated completed private root into its successor."""
import argparse,json,shutil
from run import ROOT,digest

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('parent');p.add_argument('label');args=p.parse_args()
    assert all(x.replace('-','').isalnum() for x in (args.parent,args.label))
    parent=ROOT/'build'/args.parent;target=ROOT/'build'/args.label
    assert not target.with_suffix('.input.json').exists()
    report=json.loads((ROOT/'research/experiments'/f'{args.parent}-result.json').read_text())
    assert report['exit']==0 and report['boundary']=='00000000' and report['completed_invocations']==1
    before=json.loads(parent.with_suffix('.input.json').read_text());after=json.loads(parent.with_suffix('.output.json').read_text())
    bundle=dict(before,entry=after['entry'],records=after['records'])
    bundle['provenance']=dict(kind='synthetic successor of a validated private root invocation',parent_label=args.parent,parent_input_sha256=digest(parent.with_suffix('.input.json')),parent_output_sha256=digest(parent.with_suffix('.output.json')),parent_result_sha256=digest(ROOT/'research/experiments'/f'{args.parent}-result.json'),origin=before.get('provenance'),method='Carry every raw mutable region and final PRNG; retain verified readonly input. No helper outcome is supplied to the port. Not a live root measurement.')
    target.with_suffix('.input.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n')
    identity=json.loads(parent.with_suffix('.identity.json').read_text());identity.update(parent_label=args.parent,synthetic=True)
    target.with_suffix('.identity.json').write_text(json.dumps(identity,indent=2)+'\n')
    target.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored=[],debugger_attached=False,private_successor=True,parent_cleanup_sha256=digest(parent.with_suffix('.cleanup.json'))),indent=2)+'\n')
    target.with_suffix('.jsonl').write_text(json.dumps(dict(event='finished',error=0,draws=0))+'\n')
    for suffix in ['table.bin','choice.json']:shutil.copyfile(parent.with_suffix('.'+suffix),target.with_suffix('.'+suffix))
    print(args.label,'raw successor of',args.parent)
if __name__=='__main__':main()
