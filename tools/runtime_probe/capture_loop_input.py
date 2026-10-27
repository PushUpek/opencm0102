"""Collect the raw root graph; the caller controls the live hold or pause."""
import struct,json
from run import ROOT

def collect_loop_input(reader,entry,args,wine,probe,prefix):
    base = entry['match']
    match_plan = [(f'match-{o}',base+o,4096) for o in range(0,65536,4096)]
    rows = reader.read(match_plan)
    raw = b''.join(bytes.fromhex(r['hex']) for r in rows)
    u32 = lambda at:struct.unpack_from('<I',raw,at)[0]
    plan = [('meta',u32(0x4792),80),('registry-base',0xae23bc,4)]
    for j in range(40):
        p = 0x4796+j*446
        for field, size, name in [(0x69,110,'staff'),(0x6d,70,'aux')]:
            pointer = u32(p+field)
            if pointer:plan.append((f'{name}-{j}',pointer,size))
    rows += reader.read(plan)
    if args.until == 'offball':
        meta = bytes.fromhex(next(r['hex'] for r in rows if r['label']=='meta'))
        extra = [('angles',0xb67c30-406,814)]
        for side in range(2):
            grid = u32(0xf56e+side*4)
            extra.append((f'grid-{side}',grid,2376))
            club = struct.unpack_from('<I',meta,0x1c+side*4)[0]
            if club:extra.append((f'club-{side}',club,0x57))
        rows += reader.read(extra)
    if args.recovery:
        recovery_globals = reader.read([('recovery-manager-global',0xb63d28,4),
            ('recovery-count',0xae2364,4),('recovery-current',0xae2c90,8),
            ('recovery-scratch',0xae2428,8),('recovery-initialized',0xae249d,1),('recovery-statics',0xb63d08,32),
            ('injury-classes',0x9e7459,3328)])
        rows += recovery_globals
        globals_by_label = {r['label']:bytes.fromhex(r['hex']) for r in recovery_globals}
        assert globals_by_label['recovery-statics'][8] & 7 == 7
        assert globals_by_label['recovery-initialized'][0] & 1, 'date static must already be initialized by the game'
        manager = struct.unpack('<I',globals_by_label['recovery-manager-global'])[0]
        manager_row = reader.read([('recovery-manager',manager,12)])[0]
        rows.append(manager_row)
        row_base,injury_base,index_limit = struct.unpack('<IIi',bytes.fromhex(manager_row['hex']))
        count = struct.unpack('<i',globals_by_label['recovery-count'])[0]
        assert 0 <= count <= 1000000 and 0 <= index_limit <= 32768
        extra = []
        for staff in [r for r in rows if r['label'].startswith('staff-')]:
            data = bytes.fromhex(staff['hex']);index = struct.unpack_from('<i',data)[0]
            if 0 <= index < count:extra.append(('recovery-row-'+staff['label'][6:],row_base+index*31,31))
            pointer = struct.unpack_from('<I',data,0x61)[0]
            if pointer:extra.append(('recovery-info-'+staff['label'][6:],pointer,64))
        if injury_base:
            size = (index_limit+1)*48
            assert size <= 524288, 'injury graph exceeds the declared capture budget'
            extra += [(f'injury-rows-{offset}',injury_base+offset,min(4096,size-offset)) for offset in range(0,size,4096)]
        rows += reader.read(extra)
    commentary_readonly=[];commentary=None
    if args.commentary:
        from capture_commentary_input import capture_commentary
        queue_rows,commentary_readonly,commentary=capture_commentary(reader,raw)
        rows+=queue_rows
    registry_base = struct.unpack('<I',bytes.fromhex(next(r['hex'] for r in rows if r['label']=='registry-base')))[0]
    for row in rows:
        if row['label'].startswith('staff-'):
            index = struct.unpack('<i',bytes.fromhex(row['hex'])[:4])[0]
            assert index >= 0 and row['address'] == registry_base+index*110
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows]) == rows
    readonly=commentary_readonly.copy()
    if args.choice:
        from capture_choice_input import capture_choice
        bundle,choice_table=capture_choice(wine,probe['pid'],dict(entry,code_base=0x400000),full_eligibility=True,all_sources=True)
        assert choice_table == (ROOT/'build/random-table.bin').read_bytes()
        for record in bundle['records']:
            if record['label'].startswith('random-table-') or base<=record['address'] and record['address']+record['size']<=base+65536:
                continue
            readonly.append(dict(record,label='choice-'+record['label'],module=0x400000<=record['address']<0xde7000))
        choice_context=dict(model=bundle['model'],sources=bundle['source_contexts'])
        if commentary is not None:choice_context.update(commentary=commentary,commentary_present=True)
        prefix.with_suffix('.choice.json').write_text(json.dumps(choice_context,separators=(',',':'))+'\n')
    return dict(entry=entry,records=rows,readonly_records=readonly)
