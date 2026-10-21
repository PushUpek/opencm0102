#!/usr/bin/env python3
"""Batch the last read plan, always with fresh bytes while the entry is held."""
import capture_choice_input as choice_graph
from capture_session import Reader

def capture_full(wine,pid,entry,previous_plan=None):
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
        bundle,table=choice_graph.capture_choice(wine,pid,entry)
    finally:choice_graph.Reader=original
    raw=b''.join(bytes.fromhex(r['hex']) for r in bundle['records'] if r['label'].startswith('match-'))
    pointer=int.from_bytes(raw[0x4792:0x4796],'little');extra=HeldReader(wine,pid).read([('dispatcher-fixture',pointer,80)])
    bundle['records'].extend(extra);bundle['dispatcher_fixture_hex']=extra[0]['hex']
    # A physical second read is mandatory; cache hits above are only within the
    # SAME held entry. No previous call's values are ever reused.
    plan=[(r['label'],r['address'],r['size']) for r in bundle['records']]
    assert physical.read(plan)==bundle['records'],'entry-held full read set changed'
    return bundle,table
