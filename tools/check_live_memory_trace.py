#!/usr/bin/env python3
import json,sys
p='research/experiments/g1-live-memory-11units-2026-10-25.jsonl'
lines=[json.loads(l) for l in open(p) if l.strip()]
h=lines[0]; rows=lines[1:]
assert h['format']=='cm-live-memory-v1'
assert len(rows)==11, len(rows)
for i,r in enumerate(rows):
 assert r['unit']==363+i, r
 assert r['period']==495
 assert r['rng'] and 'cursor' in r['rng']
assert all(int(rows[i+1]['rng']['cursor'],16)>=int(rows[i]['rng']['cursor'],16) for i in range(10))
print('PASS units=363..373 rows=11 rng_cursor=0x%X..0x%X' % (int(rows[0]['rng']['cursor'],16),int(rows[-1]['rng']['cursor'],16)))
