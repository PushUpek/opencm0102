"""Preserve the complete raw23-byte story table used by00757DA0 at a held root."""
import struct
import json
import hashlib


def capture_story_registry_context(reader):
    rows = reader.read([('story-registry-root', 0xb6b7c8, 4)])
    manager, = struct.unpack('<I', bytes.fromhex(rows[0]['hex']))
    count = 0
    if manager:
        rows += reader.read([('story-registry-manager', manager, 12)])
        table, _, count = struct.unpack('<IIi', bytes.fromhex(rows[-1]['hex']))
        assert 0 <= count <= 1000000, 'Story registry exceeds the capture budget'
        size = count * 23
        assert not size or 0x10000 <= table < table + size <= 0x80000000, 'Invalid story table span'
        plan = [('story-registry-table-'+str(offset), table+offset, min(4096,size-offset))
                for offset in range(0,size,4096)]
        rows += reader.read(plan)
    # Keep ordering and duplicates: native bsearch subdivision depends on both.
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows]) == rows, \
        'Story registry changed while held'
    return dict(manager=manager,count=count,stride=23,records=rows)


def write_story_registry_context(reader, entry, prefix, phase):
    assert phase in ('input', 'output')
    story = capture_story_registry_context(reader)
    path = prefix.with_suffix('.story-'+phase+'.json')
    # Entry and exit tables are separate immutable packets, including when
    # the registry allocation or size changes during a complete match.
    with path.open('x') as handle:
        handle.write(json.dumps(story,separators=(',',':'))+'\n')
    return dict(file=path.name,sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                count=story['count'],held_entry=entry)
