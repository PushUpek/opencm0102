"""Collect the raw root graph; the caller controls the live hold or pause."""
import struct,json
from run import ROOT

def capture_event_registry(reader):
    rows = reader.read([('event-manager', 0xb63d28, 4)])
    manager, = struct.unpack('<I', bytes.fromhex(rows[0]['hex']))
    assert manager
    rows += reader.read([('event-owner', manager + 0x28, 4)])
    owner, = struct.unpack('<I', bytes.fromhex(rows[-1]['hex']))
    if owner:
        rows += reader.read([('event-list', owner, 14)])
        count, node, tail, cursor = struct.unpack('<HIII', bytes.fromhex(rows[-1]['hex']))
        assert count <= 4096, 'event registry exceeds the capture budget'
        seen = set()
        previous = 0
        payloads = []
        pages = {}
        def read_node(index,address):
            # Held process: reuse raw pages only during this list walk. Keep
            # exact 14-byte node records and independently reread every node
            # below, so neither cached pages nor guessed links enter replay.
            page=address&~4095
            if address+14<=page+4096:
                if page not in pages:
                    try:
                        pages[page]=bytes.fromhex(reader.read([('event-node-page',page,4096)])[0]['hex'])
                    except RuntimeError:
                        pages[page]=None
                if pages[page] is not None:
                    raw=pages[page][address-page:address-page+14]
                    return dict(address=address,size=14,hex=raw.hex(),label=f'event-node-{index}')
            return reader.read([(f'event-node-{index}',address,14)])[0]
        for index in range(count):
            assert node and node not in seen
            seen.add(node)
            rows.append(read_node(index,node))
            payload, size, following, back = struct.unpack('<IHII', bytes.fromhex(rows[-1]['hex']))
            assert payload and size == 6 and back == previous
            payloads.append((f'event-payload-{index}', payload, size))
            previous, node = node, following
        assert not node and previous == tail and (not cursor or cursor in seen)
        assert len({p[1] for p in payloads}) == len(payloads)
        rows += reader.read(payloads)
    plan = [(row['label'], row['address'], row['size']) for row in rows]
    assert reader.read(plan) == rows, 'event registry changed during the held read'
    return rows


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
        # Club/nation/secondary pointers belong to staff, not the player
        # counters at+1A/+1E/+39 (player rating itself is the byte+1B).
        player_rows=[];seen=set()
        for index in range(40):
            staff_row=next((r for r in rows if r['label']=='staff-'+str(index)),None)
            if staff_row is None:continue
            staff_data=bytes.fromhex(staff_row['hex'])
            for offset,size,name in ((0x39,0x57,'player-club'),(0x1A,4,'player-nation'),(0x1E,4,'player-secondary')):
                pointer=struct.unpack_from('<I',staff_data,offset)[0]
                if 0x10000<=pointer<0x80000000 and pointer not in seen:
                    seen.add(pointer);player_rows.append((f'{name}-{index}',pointer,size))
        if player_rows:
            try:
                rows += reader.read(player_rows)
            except RuntimeError:
                # A freed club pointer aborts the batch; keep the readable ones.
                for row in player_rows:
                    try:rows += reader.read([row])
                    except RuntimeError:pass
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
    if getattr(args,'direction_context',False):
        from capture_direction_context import capture_direction_context
        rows += capture_direction_context(reader,raw)
    if getattr(args,'restart_context',False):
        from capture_restart_context import capture_restart_context
        rows += capture_restart_context(reader,raw)
    if getattr(args,'restart_calendar',False):
        from capture_restart_context import capture_restart_calendar_context
        rows += capture_restart_calendar_context(reader)
    if getattr(args,'restart_names',False):
        from capture_restart_name_context import capture_restart_name_context
        rows += capture_restart_name_context(reader,raw)
    if getattr(args,'shot_names',False):
        from capture_shot_name_context import capture_shot_name_context
        rows += capture_shot_name_context(reader,raw)
    if getattr(args,'restart_domestic',False):
        from capture_restart_domestic_context import capture_restart_domestic_context
        rows += capture_restart_domestic_context(reader,raw)
    if getattr(args,'coach_league',False):
        from capture_coach_league_context import capture_coach_league_context
        rows += capture_coach_league_context(reader,raw)
    if getattr(args,'coach_history',False):
        from capture_coach_history_context import capture_coach_history_context
        rows += capture_coach_history_context(reader,rows)
    if getattr(args,'league_terminal_context',False):
        from capture_league_terminal_context import capture_league_terminal_context
        rows += capture_league_terminal_context(reader,entry,raw)
    registry_base = struct.unpack('<I',bytes.fromhex(next(r['hex'] for r in rows if r['label']=='registry-base')))[0]
    for row in rows:
        if row['label'].startswith('staff-'):
            index = struct.unpack('<i',bytes.fromhex(row['hex'])[:4])[0]
            assert index >= 0 and row['address'] == registry_base+index*110
    physical_rows=[{k:v for k,v in row.items() if k!='module'} for row in rows]
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows]) == physical_rows
    readonly=commentary_readonly.copy()
    if getattr(args,'through_half_time',False) or getattr(args,'restart_world',False):
        from capture_restart_club_context import capture_restart_alias_context, capture_restart_club_context
        from capture_restart_story_context import capture_restart_story_context
        meta=bytes.fromhex(next(r['hex'] for r in rows if r['label']=='meta'))
        clubs=struct.unpack_from('<2I',meta,0x1C)
        roots={'restart-world-root','restart-league-root','restart-club-limits','restart-finance-root'}
        readonly.extend(dict(row,module=row['label'] in roots) for row in capture_restart_club_context(reader,clubs))
        readonly.extend(capture_restart_alias_context(reader))
        readonly.extend(dict(row,module=True) for row in capture_restart_story_context(reader))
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
    result = dict(entry=entry,records=rows,readonly_records=readonly)
    if getattr(args,'coach_season_context',False):
        from capture_coach_season_context import write_coach_season_context
        result['coach_season_context']=write_coach_season_context(reader,entry,prefix,'input',raw)
    if getattr(args, 'story_registry', False):
        from capture_story_registry_context import write_story_registry_context
        # Keep a separate raw packet: the complete story table can exceed the
        # simulator's1MiB fixture arena. No filtering or synthetic empty table.
        result['story_context'] = write_story_registry_context(reader,entry,prefix,'input')
    if getattr(args, 'refresh_context', False):
        from capture_loop_refresh_context import capture_loop_refresh_context
        context = capture_loop_refresh_context(reader,raw,rows)
        path = prefix.with_suffix('.refresh-input.json')
        path.write_text(json.dumps(context,separators=(',',':'),allow_nan=False)+'\n')
        import hashlib
        result['refresh_context'] = dict(file=path.name,sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                                         players=len(context['bundle']['cases']),held_entry=entry)
    if getattr(args, 'formation_context', False):
        from capture_coach_formation_context import write_coach_formation_context
        result['formation_context']=write_coach_formation_context(reader,entry,prefix,'input')
    if getattr(args, 'publication_context', False):
        from capture_publication_context import write_publication_context
        result['publication_context']=write_publication_context(reader,entry,prefix,'input',raw,league=getattr(args,'league_publication_context',False))
    return result
