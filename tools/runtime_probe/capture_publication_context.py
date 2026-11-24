"""Capture raw final-publication inputs at a held match root."""
import hashlib
import json
import struct


# 0076D940 compares competition[0] with these nine raw IDs. 006D26B0
# only tests B74318 for zero; it does not dereference that pointer.
LEAGUE_PUBLICATION_GLOBALS = (0xB74318, 0x9CF79C, 0x9CF7A0, 0x9CF7A4,
                              0x9CF7A8, 0x9CF7AC, 0x9CF790, 0x9CF8A0,
                              0x9CF78C, 0x9CF964)


def capture_publication_context(reader, entry, raw_match, league=False):
    assert len(raw_match) == 65536
    record, meta = struct.unpack_from('<2I', raw_match, 0x478E)
    plan = [('publication-switch', 0xB67DC8, 4),
            ('publication-match-pointers', entry['match']+0x478E, 8)]
    if record:
        plan.append(('publication-list', record, 14))
    if meta:
        plan.append(('publication-meta', meta, 80))
    if league:
        plan += [(f'publication-league-global-{address:08x}', address, 4)
                 for address in LEAGUE_PUBLICATION_GLOBALS]
    rows = reader.read(plan)
    assert bytes.fromhex(rows[1]['hex']) == raw_match[0x478E:0x4796]
    if record:
        header = next(r for r in rows if r['label']=='publication-list')
        count, node, tail, cursor = struct.unpack('<hIII', bytes.fromhex(header['hex']))
        assert 0 <= count <= 4096, 'publication count outside budget'
        seen = set()
        payloads = set()
        previous = 0
        total = 0
        for index in range(count):
            assert node and node not in seen, 'publication node missing or cyclic'
            seen.add(node)
            row = reader.read([(f'publication-node-{index}', node, 14)])[0]
            rows.append(row)
            payload, size, following, back = struct.unpack('<IHII', bytes.fromhex(row['hex']))
            assert payload and payload not in payloads and back == previous
            assert 0 < size <= 4096, 'publication payload outside budget'
            total += size
            assert total <= 1048576, 'publication graph outside budget'
            payloads.add(payload)
            rows += reader.read([(f'publication-payload-{index}', payload, size)])
            previous, node = node, following
        if count:
            assert not node and previous == tail and (not cursor or cursor in seen)
        # For count0, preserve opaque head/tail/cursor bytes without guessing
        # their meaning or inventing NULL pointers.
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows]) == rows, 'publication context changed during held read'
    return rows


def write_publication_context(reader, entry, prefix, stage, raw_match, league=False):
    assert stage in ('input', 'output')
    rows = capture_publication_context(reader, entry, raw_match, league=league)
    path = prefix.with_suffix('.publication-'+stage+'.json')
    packet = dict(kind='raw-final-publication-context-v2' if league else 'raw-final-publication-context-v1', entry=entry, records=rows,
                  reread_equal=True, scope='Raw same-held-root switch and complete bounded publication list; no helper answers or later-session backfill.')
    if league:
        packet['league_globals'] = 'Raw B74318 and nine 0076D940 classification IDs; no classification result. This does not claim the complete league FT graph.'
    encoded = (json.dumps(packet,separators=(',',':'))+'\n').encode()
    assert not path.exists(), 'Preserve the existing held publication packet'
    path.write_bytes(encoded)
    return dict(file=path.name,sha256=hashlib.sha256(encoded).hexdigest(),held_entry=entry,records=len(rows))
