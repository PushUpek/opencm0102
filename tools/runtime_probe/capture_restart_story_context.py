"""Raw runtime club IDs used by restart commentary; no supplied decisions."""
ADDRESSES=(0x9d0230,0x9d0234,0x9d0238,0x9d0268,0x9d023c,0x9d0240,0x9d0244)


def capture_restart_story_context(reader):
    rows=reader.read([('restart-story-id-'+hex(a),a,4) for a in ADDRESSES])
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows])==rows,'Restart story IDs changed during traversal'
    return rows
