#!/usr/bin/env python3
"""Controlled reader checks only; not a live season capture."""
import struct,json,hashlib,tempfile
from pathlib import Path
from capture_coach_season_context import capture_coach_season_context,write_coach_season_context

class Reader:
    def __init__(self,active=False,count=2,drift=None):
        self.calls=0;self.drift=drift;self.blocks={};self.seen={}
        def put(at,b):self.blocks[at]=bytes(b)
        put(0xde1f54,struct.pack('<I',0x1000));put(0xae2364,struct.pack('<I',32))
        put(0x186e,struct.pack('<I',0x2000));put(0x193a,struct.pack('<II',0x3000,count))
        put(0x4000,struct.pack('<I',3));put(0x4100,struct.pack('<I',40))
        put(0x2018,bytes([0x20 if active else 0])+bytes(7))
        put(0x3000,bytes(28))
        put(0x401a,struct.pack('<II',0x5000,0x5100))
        put(0x5000,struct.pack('<I',97));put(0x507f,bytes([2]))
        put(0x5100,struct.pack('<I',14));put(0x517f,bytes([0]))
        put(0x9cf4ac,struct.pack('<I',42))
    def read(self,plan):
        self.calls+=1;out=[]
        for label,at,size in plan:
            b=self.blocks[at];assert len(b)==size
            if self.drift==at and self.seen.get(at,0)>0:b=bytes([b[0]^1])+b[1:]
            self.seen[at]=self.seen.get(at,0)+1
            out.append(dict(label=label,address=at,size=size,hex=b.hex()))
        return out

def main():
    raw=bytearray(65536)
    for j in range(40):struct.pack_into('<I',raw,0x4796+j*446+0x69,0x4000 if j%2 else 0x4100)
    count=0
    for active in [False,True]:
        rows=capture_coach_season_context(Reader(active),raw)
        assert any(r['label'].startswith('coach-season-table-')and r['label']!='coach-season-table-header'for r in rows)==active
        assert len([r for r in rows if r['label'].startswith('coach-season-player-flags-')])==1
        assert sum(r['module']for r in rows)==(3 if active else 2);count+=1
    for at in [0xde1f54,0xae2364,0x186e,0x193a,0x4000,0x4100,0x2018,0x3000,0x401a,0x5000,0x507f,0x5100,0x517f,0x9cf4ac]:
        try:capture_coach_season_context(Reader(True,drift=at),raw)
        except AssertionError:count+=1
        else:raise AssertionError(('drift undetected',hex(at)))
    for n in [200001,0xffffffff]:
        try:capture_coach_season_context(Reader(count=n),raw)
        except AssertionError:count+=1
        else:raise AssertionError('extent accepted')
    reader=Reader();reader.blocks[0xde1f54]=bytes(4)
    try:capture_coach_season_context(reader,raw)
    except AssertionError:count+=1
    else:raise AssertionError('NULL manager accepted')
    reader=Reader(True);reader.blocks[0x401a]=bytes(8)
    try:capture_coach_season_context(reader,raw)
    except AssertionError:count+=1
    else:raise AssertionError('NULL reached nationality accepted')
    reader=Reader(True);reader.blocks[0x401a]=struct.pack('<II',0x5000,0x5000)
    rows=capture_coach_season_context(reader,raw)
    assert len([r for r in rows if r['label'].startswith('coach-season-nationality-class-')])==1;count+=1
    with tempfile.TemporaryDirectory()as folder:
        prefix=Path(folder)/'held'
        for phase in ['input','output']:
            record=write_coach_season_context(Reader(True),{'match':123},prefix,phase,raw)
            packet=prefix.with_suffix('.coach-season-'+phase+'.json')
            assert record['sha256']==hashlib.sha256(packet.read_bytes()).hexdigest()
            assert json.loads(packet.read_text())['records']==capture_coach_season_context(Reader(True),raw)
            count+=1
        try:write_coach_season_context(Reader(True),{'match':123},prefix,'input',raw)
        except FileExistsError:count+=1
        else:raise AssertionError('Existing held packet overwritten')
    print(f'coach season capture checks={count} mismatches=0 (controlled reader only)')
if __name__=='__main__':main()
