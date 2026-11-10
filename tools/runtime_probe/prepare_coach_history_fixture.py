#!/usr/bin/env python3
"""Build component inputs from a separate immutable raw history snapshot."""
import argparse
import hashlib
import json
import struct
from pathlib import Path
from run import ROOT

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('label');args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    source=ROOT/'build'/(args.label+'.input.json');bundle=json.loads(source.read_text())
    rows={r['label']:r for r in bundle['records']}
    data=lambda label:bytes.fromhex(rows[label]['hex'])
    count=struct.unpack('<i',data('coach-history-player-count'))[0]
    infos=sorted((name,r) for name,r in rows.items() if name.startswith('coach-history-info-'))
    cases=[];origins=[]
    for name,info in infos:
        player=struct.unpack_from('<i',bytes.fromhex(info['hex']))[0]
        assert player>=0
        for kind in range(1,7):
            index=struct.unpack_from('<i',data('coach-history-index-'+str(player)),(kind-1)*4)[0] if player<count else -1
            record=data('coach-history-record-'+str(index)) if index>=0 else bytes(32)
            for field,fallback in [(18,0x40d9999a),(18,0x40d00000),(20,0x3faccccd)]:
                cases.append((player,kind,field,fallback,index>=0,record))
                origins.append(dict(info=name,info_address=info['address'],player_id=player,kind=kind,field=field,fallback_bits=f'{fallback:08x}',history_index=index))
    raw=bytearray(struct.pack('<3I',0x31485350,len(cases)*3,72))
    for pc in range(3):
        for player,kind,field,fallback,present,record in cases:
            raw+=struct.pack('<7I',pc,player,count,kind,field,present,fallback)+record+bytes(12)
    output=ROOT/'build'/(args.label+'.history-fixture.bin')
    if output.exists():assert output.read_bytes()==raw,'Refusing to replace a changed history fixture'
    else:output.write_bytes(raw)
    report=dict(source=str(source.relative_to(ROOT)),source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
                fixture=str(output.relative_to(ROOT)),fixture_sha256=hashlib.sha256(raw).hexdigest(),
                players=len(infos),cases=len(cases)*3,player_count=count,queries_per_precision=origins,
                provenance=bundle.get('provenance'),scope='Raw records from this snapshot only. Zero result bytes are placeholders for an independent original-code oracle. No history values are supplied to an older G2 capture or to the production coach.')
    (ROOT/'research/experiments'/(args.label+'-history-fixture.json')).write_text(json.dumps(report,indent=2)+'\n')
    print('history fixture players',len(infos),'cases',len(cases)*3)

if __name__=='__main__':main()
