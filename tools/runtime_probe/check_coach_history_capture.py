#!/usr/bin/env python3
"""Exercise sparse history graphs and reject changes during the held read."""
import hashlib
import json
import struct
from pathlib import Path
from capture_coach_history_context import capture_coach_history_context

class Reader:
    def __init__(self,change=False,bad_index=False):
        self.memory={};self.change=change;self.reads=0
        def add(at,data):
            for j,b in enumerate(data):self.memory[at+j]=b
        word=lambda v:struct.pack('<I',v)
        add(0xae236c,word(8));add(0xb74350,word(0x1000000))
        header=bytearray(0x34);struct.pack_into('<I',header,4,0x2000000);struct.pack_into('<I',header,0x30,0x3000000);add(0x1000000,header)
        for index,address in [(7,0x4000000),(8,0x4000100)]:
            info=bytearray(70);struct.pack_into('<I',info,0,index);add(address,info)
        indices=bytearray(39);struct.pack_into('<6i',indices,0,-1,12,-2,3,-1,1000000 if bad_index else 9);add(0x3000000+7*39,indices)
        for index in [3,9,12]:add(0x2000000+index*32,bytes([index])*32)

    def read(self,plan):
        result=[]
        for label,address,size in plan:
            if address==0xae236c:
                self.reads+=1
                if self.change and self.reads==2:self.memory[address]=9
            raw=bytes(self.memory[address+j] for j in range(size))
            result.append(dict(label=label,address=address,size=size,hex=raw.hex()))
        return result

def main():
    staff=[]
    for j,pointer in enumerate([0x4000000,0x4000100,0x4000000]):
        raw=bytearray(110);struct.pack_into('<I',raw,0x61,pointer)
        staff.append(dict(label='staff-'+str(j),address=0x5000000+j*110,size=110,hex=raw.hex()))
    rows=capture_coach_history_context(Reader(),staff)
    labels={r['label'] for r in rows}
    assert len(rows)==9 and {'coach-history-record-3','coach-history-record-9','coach-history-record-12'}<=labels
    assert len([r for r in rows if r['label'].startswith('coach-history-info-')])==2
    assert len([r for r in rows if r['label'].startswith('coach-history-index-')])==1
    assert [r['label'] for r in rows if r['module']]==['coach-history-player-count','coach-history-manager-root']
    detected=[]
    for name,reader in [('changed_snapshot',Reader(change=True)),('unbounded_record_index',Reader(bad_index=True))]:
        try:capture_coach_history_context(reader,staff)
        except AssertionError:detected.append(name)
        else:raise AssertionError('collector accepted '+name)
    root=Path(__file__).resolve().parents[2]
    sources=['tools/runtime_probe/capture_coach_history_context.py','tools/runtime_probe/check_coach_history_capture.py','tools/runtime_probe/capture_loop_input.py','tools/runtime_probe/run_loop_entry_capture.py']
    report=dict(sparse_graph=True,unaligned_39_byte_index=True,negative_record_indices_are_absent=True,
                player_out_of_range_skipped=True,duplicate_info_pointer_deduplicated=True,records=len(rows),
                detected=detected,sources_sha256={p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in sources},
                scope='Collector contract test with artificial memory reader. No native capture and no live G2 coverage.')
    (root/'research/experiments/coach-history-collector-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n')
    print('coach history collector: sparse graph PASS; changed snapshot and unbounded index rejected')

if __name__=='__main__':main()
