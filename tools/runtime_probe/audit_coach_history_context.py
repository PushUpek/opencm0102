#!/usr/bin/env python3
"""Check saved raw coverage of history roots without filling missing bytes."""
import argparse
import hashlib
import json
from pathlib import Path
from run import ROOT

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label');args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    paths=[ROOT/'build'/(args.label+suffix) for suffix in ['.input.json','.refresh-input.json']]
    rows=[]
    def visit(value,source):
        if isinstance(value,dict):
            if isinstance(value.get('address'),int) and isinstance(value.get('hex'),str):
                rows.append(dict(value,source=str(source.relative_to(ROOT))))
            for child in value.values():visit(child,source)
        elif isinstance(value,list):
            for child in value:visit(child,source)
    for path in paths:
        if path.exists():visit(json.loads(path.read_text()),path)
    results=[]
    for address,name in [(0xae236c,'player_history_count'),(0xb74350,'history_manager_pointer')]:
        matches=[]
        for row in rows:
            raw=bytes.fromhex(row['hex']);offset=address-row['address']
            if 0<=offset and offset+4<=len(raw):
                matches.append(dict(source=row['source'],label=row.get('label'),address=row['address'],bytes=raw[offset:offset+4].hex()))
        results.append(dict(name=name,address=f'{address:08x}',covered=bool(matches),matches=matches))
    report=dict(raw_rows_examined=len(rows),roots=results,
                inputs_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths if p.exists()},
                scope='Raw saved address coverage only. Does not infer absent counts/pointers from other globals, EXE initial values or later live reads. Covered roots alone would not prove full history graph coverage.')
    path=ROOT/'research/experiments'/(args.label+'-coach-history-coverage.json')
    path.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(dict(rows=len(rows),roots=[dict(name=r['name'],covered=r['covered']) for r in results])))

if __name__=='__main__':main()
