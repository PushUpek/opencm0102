#!/usr/bin/env python3
"""Batch the last read plan, always with fresh bytes while the entry is held."""
import capture_choice_input as choice_graph
from capture_session import Reader

def capture_full(wine,pid,entry,previous_plan=None,late=False,all_sources=False):
    physical=Reader(wine,pid)
    initial=physical.read(previous_plan) if previous_plan else []
    cache={(r['address'],r['size']):r for r in initial}
    class HeldReader:
        def __init__(self,wine,pid):pass
        def read(self,plan):
            missing=[p for p in plan if (p[1],p[2]) not in cache]
            if missing:
                cache.update({(r['address'],r['size']):r for r in physical.read(missing)})
            return [dict(cache[(address,size)],label=label) for label,address,size in plan]
    original=choice_graph.Reader
    try:
        choice_graph.Reader=HeldReader
        bundle,table=choice_graph.capture_choice(wine,pid,entry,full_eligibility=late,all_sources=all_sources)
    finally:choice_graph.Reader=original
    raw=b''.join(bytes.fromhex(r['hex']) for r in bundle['records'] if r['label'].startswith('match-'))
    pointer=int.from_bytes(raw[0x4792:0x4796],'little');extra=HeldReader(wine,pid).read([('dispatcher-fixture',pointer,80)])
    bundle['records'].extend(extra);bundle['dispatcher_fixture_hex']=extra[0]['hex']
    if late:
        # Reuse only bytes from this held entry; modules can be rebased in self-test.
        from struct import unpack_from
        code=entry['code_base'];held=HeldReader(wine,pid)
        root=held.read([('late-calendar-root',code+0xb63c98-0x400000,4)])[0]
        bundle['records'].append(root);pointer=unpack_from('<I',bytes.fromhex(root['hex']))[0]
        blocks=[]
        if pointer:
            header=held.read([('late-calendar-header',pointer,8)])[0];bundle['records'].append(header)
            states,n=unpack_from('<Ii',bytes.fromhex(header['hex']));assert states and 1<=n<=32
            plan=[(f'late-calendar-{i}-{offset:x}',states+i*0xa6ef+offset,4) for i in range(n) for offset in (0x9ace,0x9a01)]
            rows=held.read(plan);bundle['records'].extend(rows)
            blocks=[[unpack_from('<I',bytes.fromhex(rows[i*2+j]['hex']))[0] for j in range(2)] for i in range(n)]
        # Required graph/calendar dependencies are not synthesized from helper answers.
        bundle['late_calendar_blocks']=blocks
        source=bytes(bundle['model']['players'][bundle['model']['subject']]['data'])
        staff_pointer=unpack_from('<I',source,0x69)[0]
        staff=next(bytes.fromhex(r['hex']) for r in bundle['records'] if r['address']==staff_pointer and r['size']==110)
        bundle['late_record5c']=int.from_bytes(staff[0x5c:0x5d],'little',signed=True)
    # A physical second read is mandatory; cache hits above are only within the
    # SAME held entry. No previous call's values are ever reused.
    plan=[(r['label'],r['address'],r['size']) for r in bundle['records']]
    assert physical.read(plan)==bundle['records'],'entry-held full read set changed'
    return bundle,table
