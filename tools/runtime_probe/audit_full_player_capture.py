#!/usr/bin/env python3
"""Validate complete live player samples and locate changes between roots."""
import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path
from run import ROOT, digest


def audit(label):
    stem=ROOT/'build'/label
    before=json.loads(stem.with_suffix('.input.json').read_text())
    after=json.loads(stem.with_suffix('.output.json').read_text())
    def players(records):
        rows=[r for r in records if r['label'].startswith('match-')]
        rows.sort(key=lambda r:r['address'])
        raw=b''.join(bytes.fromhex(r['hex']) for r in rows)
        assert len(raw)==65536
        return raw[0x4796:0x4796+40*446]
    first,last=players(before['records']),players(after['records'])
    previous=None
    returns=samples=0
    between=[]
    fields=Counter()
    finished=None
    with stem.with_suffix('.jsonl').open() as trace:
        for line in trace:
            event=json.loads(line)
            kind=event['event']
            if kind=='finished':finished=event
            if kind not in ['root_entry','root_return']:continue
            raw=bytes.fromhex(event['players'])
            assert len(raw)==40*446, 'incomplete player records'
            assert raw[0x10a::446]==bytes.fromhex(event['p10a']), 'player digest mismatch'
            root=event['root']
            assert (kind,root)==('root_entry' if samples%2==0 else 'root_return',samples//2)
            if samples==0:assert raw==first, 'held-entry players differ'
            if kind=='root_entry' and previous!=raw and previous is not None:
                changes=[]
                for offset,(old,new) in enumerate(zip(previous,raw)):
                    if old!=new:
                        player,field=divmod(offset,446)
                        changes.append(dict(player=player,field=f'{field:03X}',before=old,after=new))
                        fields[f'{field:03X}']+=1
                between.append(dict(root=root,changed_bytes=len(changes),changes=changes,
                                    before_sha256=hashlib.sha256(previous).hexdigest(),after_sha256=hashlib.sha256(raw).hexdigest()))
            if kind=='root_return':
                previous=raw
                returns+=1
            samples+=1
    assert finished is not None and finished['error']==0, 'trace did not finish cleanly'
    assert samples==2*returns and returns>0
    assert previous==last, 'held-exit players differ'
    paths=[stem.with_suffix('.'+s) for s in ['input.json','output.json','jsonl','identity.json','cleanup.json']]
    return dict(label=label,complete_roots=returns,samples=samples,bytes_per_sample=40*446,
                held_entry_and_exit_equal=True,digests_equal=True,between_root_changes=between,
                field_histogram=dict(fields.most_common()),inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in paths},
                source_sha256=digest(Path(__file__)),
                scope='Complete raw player records at actual root entries/returns. Changes between samples lie outside those root invocations; no function attribution or comparison with the port is implied.')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    report=audit(args.label)
    destination=ROOT/'research/experiments'/(args.label+'-full-players.json')
    destination.write_text(json.dumps(report,indent=2)+'\n')
    print(args.label,'complete_roots='+str(report['complete_roots']),'full_player_samples='+str(report['samples']),
          'between_root_changes='+str(len(report['between_root_changes'])))


if __name__=='__main__':main()
