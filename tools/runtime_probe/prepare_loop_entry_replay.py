#!/usr/bin/env python3
"""Relocate explicitly typed captured pointers; retain every other raw byte."""
import argparse
import hashlib
import json
import struct
from pathlib import Path
from run import ROOT, digest

MANAGER_ROW_SIZE = 145
MANAGER_TABLE = 'choice-manager-table-'
CAPTURE_TABLE_SHA256 = 'e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'


def load_partial_capture(prefix):
    path = ROOT/'research'/'experiments'/(prefix.name+'-partial.json')
    report = json.loads(path.read_text())
    assert report['label'] == prefix.name
    suffixes = ('input.json','identity.json','choice.json','jsonl')
    expected = {prefix.with_suffix('.'+suffix).name:digest(prefix.with_suffix('.'+suffix)) for suffix in suffixes}
    assert report['source_sha256'] == expected
    table = ROOT/'build'/'random-table.bin'
    assert digest(table) == CAPTURE_TABLE_SHA256
    return report, path, table


def relevant_choice_changes(before, after):
    baseline = {row['label']: row for row in before.get('readonly_records', [])}
    for row in after.get('readonly_changes', []):
        label = row['label']
        if not label.startswith(MANAGER_TABLE):
            yield label
            continue
        original = baseline[label]
        assert row['address'] == original['address'] and row['size'] == original['size']
        offset = int(label.removeprefix(MANAGER_TABLE))
        left, right = (bytes.fromhex(item['hex']) for item in (original, row))
        assert len(left) == len(right) == row['size']
        # The choice graph reads +56/+5A and the close free-kick selector
        # reads four signed dwords at +5E; corner selection reads four at +6E.
        if any(a != b and 0x56 <= (offset+i) % MANAGER_ROW_SIZE < 0x7e
               for i, (a, b) in enumerate(zip(left, right))):
            yield label


def prepare_live_choice(prefix, before):
    chunks = {int(row['label'].removeprefix(MANAGER_TABLE)): bytes.fromhex(row['hex'])
              for row in before['readonly_records'] if row['label'].startswith(MANAGER_TABLE)}
    table = bytearray()
    for offset, chunk in sorted(chunks.items()):
        assert offset == len(table)
        table.extend(chunk)
    choice = json.loads(prefix.with_suffix('.choice.json').read_text())
    assert len(table) == (choice['model']['external'][0]['base_count']+32)*MANAGER_ROW_SIZE
    choice['free_kick_takers'] = [struct.unpack_from('<4i', table, offset+0x5e)
                                  for offset in range(0, len(table), MANAGER_ROW_SIZE)]
    choice['corner_takers'] = [struct.unpack_from('<4i', table, offset+0x6e)
                                for offset in range(0, len(table), MANAGER_ROW_SIZE)]
    if 'late_calendar_blocks' in before:
        choice['calendar_blocks'] = [[int(lo), int(hi)] for lo, hi in before['late_calendar_blocks']]
    choice['calendar_unknown'] = 'calendar_blocks' not in choice
    prefix.with_suffix('.series-choice.json').write_text(json.dumps(choice,separators=(',',':'))+'\n')


def pack_event_registry(rows):
    by_label = {row['label']: row for row in rows}
    assert len(by_label) == len(rows)
    def read(label, address, layout):
        row = by_label.pop(label)
        assert row['address'] == address
        return struct.unpack(layout, bytes.fromhex(row['hex']))

    manager, = read('event-manager', 0xb63d28, '<I')
    assert manager
    owner, = read('event-owner', manager + 0x28, '<I')
    packed = bytearray(struct.pack('<III', bool(owner), 0xffffffff, 0))
    if owner:
        count, node, tail, cursor = read('event-list', owner, '<HIII')
        assert count <= 4096
        previous = 0
        seen = set()
        payloads = set()
        struct.pack_into('<I', packed, 8, count)
        for index in range(count):
            assert node and node not in seen
            seen.add(node)
            if node == cursor:
                struct.pack_into('<I', packed, 4, index)
            payload, size, following, back = read(f'event-node-{index}', node, '<IHII')
            assert payload and payload not in payloads and size == 6 and back == previous
            payloads.add(payload)
            packed.extend(read(f'event-payload-{index}', payload, '<6s')[0])
            previous, node = node, following
        assert not node and previous == tail and (not cursor or cursor in seen)
    assert not by_label
    return packed


def pack_period_publication(rows, captured):
    by_label = {row['label']: row for row in rows}

    def read(label, address, layout):
        record = by_label[label]
        assert record['address'] == address and record['size'] == struct.calcsize(layout)
        return struct.unpack(layout, bytes.fromhex(record['hex']))

    staff_count, = read('staff-count', 0xAE2364, '<I')
    extra_clubs, _, _, club_count = read('club-limits', 0xAE2350, '<4I')
    session_root, = read('session-root', 0xB63C98, '<I')
    session_base, session_count = read('session-table', session_root, '<II')
    assert 0 < session_count <= 16
    publication_root, = read('publication-root', 0xB67DC8, '<I')
    meta = bytes.fromhex(next(row['hex'] for row in captured if row['label'] == 'meta'))
    values = [0x31425550, staff_count, club_count, extra_clubs, session_count]
    for side in range(2):
        club, = struct.unpack_from('<I', meta, 0x1C+side*4)
        raw = bytes.fromhex(next(row['hex'] for row in captured if row['label'] == f'restart-club-{club:#x}'))
        coach, = struct.unpack_from('<I', raw, 0xCF)
        if not coach:
            values += [0, 0, 0]
            continue
        staff, = read(f'coach-{side}', coach, '<I')
        index = staff-staff_count+16
        assert 0 <= index < session_count
        session = session_base+42735*index
        blocked, = read(f'session-{side}', session+0x9A01, '<I')
        excluded, = read(f'session-block-{side}', session+0x9ACE, '<I')
        values += [staff, excluded, blocked]
    match = b''.join(bytes.fromhex(row['hex']) for row in captured if row['label'].startswith('match-'))
    fixture, = struct.unpack_from('<I', match, 0x478E)
    count, source, destination = read('publication-fixture', fixture, '<hI4xI')
    assert count == 0 and source == destination
    values += [fixture, bool(publication_root)]
    return struct.pack('<13I', *values)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--live-series', action='store_true')
    parser.add_argument('--prefix-only', action='store_true')
    parser.add_argument('--coach-context', action='store_true', help='Opt-in typed team pointers and capability114 for coach selection')
    args = parser.parse_args()
    assert not args.prefix_only or args.live_series
    prefix = ROOT/'build'/args.label
    before = json.loads(prefix.with_suffix('.input.json').read_text())
    after = None if args.prefix_only else json.loads(prefix.with_suffix('.output.json').read_text())
    base = before['entry']['match']
    identity = json.loads(prefix.with_suffix('.identity.json').read_text())
    alias_context_path = ROOT/'research/experiments'/(args.label+'-restart-alias-context.json')
    alias_rows = [r for r in before.get('readonly_records', []) if r['label'].startswith('restart-alias-')]
    later_alias_context = args.live_series and identity.get('through_half_time') and not alias_rows and alias_context_path.exists()
    if later_alias_context:
        aliases = json.loads(alias_context_path.read_text())
        assert aliases['source_sha256'] == digest(prefix.with_suffix('.input.json'))
        assert aliases['pid'] == identity['probe']['pid']
        alias_rows = aliases['records']
    events = [json.loads(line) for line in prefix.with_suffix('.jsonl').read_text().splitlines()]
    if args.prefix_only:
        partial, report_path, random_table = load_partial_capture(prefix)
        returns = [row for row in events if row['event'] == 'root_return']
        assert len(returns) == partial['live_roots'] and events[-1]['error'] == partial['tracer_exit']
        identity.update(source_kind='single attached live match', loop_attempts=len(returns), completed_invocations=len(returns))
    if args.live_series:
        assert identity.get('source_kind')=='single attached live match'
        assert identity['loop_attempts']==identity['completed_invocations']
        changes = list(relevant_choice_changes(before, after or {}))
        assert not changes, ('consumed choice input changed between the live snapshots', changes)
        prepare_live_choice(prefix, before)
        captured = {r['label'] for r in before['records']}
        readonly = {r['label'] for r in before.get('readonly_records', [])}
        has_restart = {'restart-seed','restart-staff-limit'} <= captured
        has_calendar = {'restart-calendar-root','restart-calendar-header'} <= captured
        domestic = {'restart-domestic-competition','restart-domestic-stats','restart-domestic-league'} <= captured
        identity.update(score_zero_mode=111, restart_throwin=has_restart, restart_case2_return=has_restart,
                        restart_rating_graph=has_restart, restart_rating_aggregate=has_restart, restart_rating_relations=has_restart,
                        restart_calendar_entry=has_calendar, restart_calendar_rows=has_calendar, checkpoint_selection_phase4=True,
                        raw_dispatch_hex=struct.pack('<II',0x31474C44,0).hex(), dispatch_pointer_fields=[])
        if 'restart-world-root' in readonly:
            identity['restart_club_context'] = True
        if domestic:
            identity.update(score_zero_mode=113,restart_domestic_context=True)
        if {'restart-name-session-root','restart-name-current-human','restart-name-staff-count'} <= captured:
            identity.update(score_zero_mode=113,restart_end_rank_context=True)
        if args.coach_context:
            assert identity['score_zero_mode']==113 and 'refresh_context' in before and has_restart and has_calendar
            identity.update(score_zero_mode=114, coach_context=True)
        if 'restart-story-id-0x9d0230' in readonly:
            identity['restart_story_context'] = True
        if 'event_registry' in before:
            start = pack_event_registry(before['event_registry'])
            end = pack_event_registry(after['event_registry']) if after else b''
            prefix.with_suffix('.registry.bin').write_bytes(struct.pack('<II', 0x31474552, len(start)) + start + end)
    endpoint = identity.get('endpoint',0x5b57c0)
    direction_context=any(r['label']=='direction-human-global' for r in before['records'])
    assert after is None or after['entry']['match'] == base
    # This optional layout promotes only already captured, immutable input bytes.
    # Existing scenarios retain their byte-for-byte historical layout.
    restart_rows=[]
    if identity.get('restart_rating_graph'):
        raw=b''.join(bytes.fromhex(r['hex']) for r in before['records'] if r['label'].startswith('match-'))
        dependencies={}
        for side in range(2):
            team=0x9032+side*0xD0
            for field,size in [(0x2F,0x82),(0x33,0x82),(0x1B,4)]:
                address=struct.unpack_from('<I',raw,team+field)[0]
                if address:dependencies[address]=max(size,dependencies.get(address,0))
        for address,size in sorted(dependencies.items()):
            source=next((r for r in before['records']+before.get('readonly_records',[]) if r['address']<=address and address+size<=r['address']+r['size']),None)
            assert source is not None, ('Missing captured restart input',hex(address),size)
            data=bytes.fromhex(source['hex'])[address-source['address']:address-source['address']+size]
            restart_rows.append(dict(label='restart-typed-'+hex(address),address=address,size=size,hex=data.hex()))
    calendar_rows=[]
    if identity.get('restart_calendar_rows'):
        calendar_rows=[r for r in before.get('readonly_records',[]) if r['label'].startswith('restart-calendar-row-')]
        restart_rows += calendar_rows
        if args.live_series:
            calendar_rows += [r for r in before['records'] if r['label'].startswith('restart-calendar-row-')]
    if identity.get('restart_club_context'):
        restart_rows += [r for r in before.get('readonly_records',[]) if r['label'].startswith('restart-world-') or r['label'] in ['restart-league-root','restart-club-limits','restart-finance-root']]
    mapping = {base:0x20000000}
    locations = {}
    cursor = 0x14000
    sizes={}
    for row in before['records']+restart_rows:sizes[row['address']]=max(sizes.get(row['address'],0),row['size'])
    for row in before['records']+restart_rows:
        if row['label'].startswith('match-'):continue
        address = row['address']
        if address not in locations:
            locations[address] = cursor;mapping[address] = 0x20000000+cursor;cursor += max(128,(sizes[address]+15)//16*16)
        assert cursor < 0xFF000
    fields = [0x4792,0x4761,0x4765,0x91DE,0xF56E,0xF572]+list(range(0x8EBC,0x8ECC,4))+list(range(0xF576,0xF5B2,4))
    # Retain legacy replay formats; the queued-action graph types the arrival pointer.
    if any(r['label']=='commentary-queue-0' for r in before['records']):fields += [0x477E,0x8F7A]
    if any(r['label']=='reception-official-context' for r in before['records']):fields += [0xF5B2,0xF5B6]
    fields += [0x8F7E+j*4 for j in range(40)]
    # Player+1A/+1E are scalar bytes (rating is written at+1B), and+39
    # is a value pair with ability at+3B. The similarly named staff fields
    # are pointers; confusing the two corrupts inactive-player garbage bytes.
    fields += [0x4796+j*446+off for j in range(40) for off in [0x69,0x6D,0x19E,0x1AA,0x1AE,0x1B2,0x1B6]]
    if endpoint==0x006E9B8A or direction_context:fields += [0x4796+j*446+0x1A6 for j in range(40)]
    fields += [0x215E+cell*90+(side*11+j)*4 for cell in range(108) for side in range(2) for j in range(11)]

    if restart_rows:
        fields += [0x9032+side*0xD0+off for side in range(2) for off in [0x12,0x1B,0x2B,0x2F,0x33]]

    if identity.get('restart_domestic_context') or identity.get('restart_end_rank_context'):
        fields += [0x9032+side*0xD0+0x37 for side in range(2)]
        fields += [0x4796+index*446+0xF9 for index in range(40)]

    if identity.get('restart_rating_relations'):fields += [0x9032+side*0xD0+0x1F for side in range(2)]
    if identity.get('coach_context'):
        fields += [0x9032+side*0xD0+off for side in range(2) for off in (0x23,0x3B)]

    def normalize(bundle):
        arena = bytearray(1048576)
        raw = b''.join(bytes.fromhex(row['hex']) for row in bundle['records'] if row['label'].startswith('match-'))
        assert len(raw) == 65536
        arena[:65536] = raw
        for row in bundle['records']+restart_rows:
            if not row['label'].startswith('match-'):
                at = locations[row['address']]
                arena[at:at+row['size']] = bytes.fromhex(row['hex'])
                if row['label'] == 'angles':
                    struct.pack_into('<II',arena,0xFF000,0x314B4E4C,0x20000000+at)
                elif row['label'] in ('meta','restart-domestic-fixture','coach-league-fixture','league-terminal-fixture'):
                    if row['label']!='meta':
                        original=next(r for r in bundle['records'] if r['label']=='meta')
                        assert (row['address'],row['size'],row['hex'])==(original['address'],original['size'],original['hex']), 'Domestic fixture alias must match captured meta exactly'
                    for field in ([0x14] if direction_context else [])+([0x18,0x1c,0x20] if any(r["label"]=="commentary-competition-context" for r in before["records"]) else [0x1c,0x20]):
                        value = struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                        struct.pack_into('<I',arena,at+field,mapping.get(value,value))
        for at in fields:
            value = struct.unpack_from('<I',raw,at)[0]
            if base <= value < base+65536:new = 0x20000000+value-base
            else:new = mapping.get(value,value)
            struct.pack_into('<I',arena,at,new)

        if restart_rows:struct.pack_into('<I',arena,0xFF120,0x31545352)
        if identity.get('restart_rating_aggregate'):
            by_label={r['label']:r for r in bundle['records']}
            seed=by_label['restart-seed']
            struct.pack_into('<II',arena,0xFF130,0x31544152,struct.unpack('<I',bytes.fromhex(seed['hex']))[0])
            for row in bundle['records']:
                label=row['label']
                offsets=[0x1a,0x1e,0x39,0x61,0x69] if label.startswith('restart-staff-0x') else [0x53,0xcf] if label.startswith('restart-club-0x') else []
                for field in offsets:
                    value=struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                    assert value==0 or value in mapping, ('Uncaptured rating pointer',label,hex(value))
                    struct.pack_into('<I',arena,locations[row['address']]+field,mapping.get(value,value))

        if identity.get('restart_rating_relations'):
            context={r['label']:r for r in bundle['records']}
            limit=struct.unpack('<I',bytes.fromhex(context['restart-staff-limit']['hex']))[0]
            addresses=[0x9cf2e4,0x9cf45c,0x9cf510,0x9cf3e4,0x9cf2dc,0x9cf224,0x9cf3f4,0x9cf360,0x9cf4f0,0x9cf434]
            ids=[struct.unpack('<I',bytes.fromhex(context['restart-nation-id-'+hex(a)]['hex']))[0] for a in addresses]
            struct.pack_into('<12I',arena,0xFF170,0x3154414E,limit,*ids)

        if identity.get('restart_calendar_entry'):
            if args.live_series:
                calendar={r['label']:r for r in before['records']}
                root=calendar['restart-calendar-root'];header=calendar['restart-calendar-header']
            else:
                calendar={r['label']:r for r in before.get('readonly_records',[])}
                root=calendar['choice-calendar-root-0'];header=calendar['choice-calendar-header-0']
            assert struct.unpack('<I',bytes.fromhex(root['hex']))[0]==header['address']
            count=struct.unpack_from('<I',bytes.fromhex(header['hex']),4)[0]
            struct.pack_into('<II',arena,0xFF1B0,0x314C4143,count)
            if identity.get('restart_calendar_rows'):
                struct.pack_into('<I',arena,0xFF1C0,0x324C4143)
                calendar_base=struct.unpack_from('<I',bytes.fromhex(header['hex']))[0]
                for row in calendar_rows:
                    index=int(row['label'].rsplit('-',1)[1]);assert 0<=index<count<=32 and row['address']==calendar_base+index*0xa6ef+0x9a01
                    struct.pack_into('<I',arena,0xFF1C4+index*4,mapping[row['address']])


        if identity.get('score_zero_mode'):struct.pack_into('<I',arena,0xFF324,identity['score_zero_mode'])
        if identity.get('restart_throwin'):struct.pack_into('<I',arena,0xFF320,8 if identity.get('restart_case2_return') else 7 if identity.get('restart_case2_complete') else 6 if identity.get('restart_case2_effects') else 5 if identity.get('restart_case2_rank') else 4 if identity.get('restart_case2_accept') else 3 if identity.get('restart_case2_choice') else 2 if identity.get('restart_resume') else 1)
        if identity.get('restart_story_context'):
            ADDRESSES=(0x9d0230,0x9d0234,0x9d0238,0x9d0268,0x9d023c,0x9d0240,0x9d0244)
            context={r['label']:r for r in before.get('readonly_records',[])}
            ids=[struct.unpack('<I',bytes.fromhex(context['restart-story-id-'+hex(address)]['hex']))[0] for address in ADDRESSES]
            struct.pack_into('<8I',arena,0xFF300,0x31595453,*ids)

        if alias_rows:
            from capture_restart_club_context import ALIAS_NATIONS, restart_alias_pairs
            values = {r['address']: struct.unpack('<I', bytes.fromhex(r['hex']))[0] for r in alias_rows}
            pairs = restart_alias_pairs()
            assert len(pairs) == 82
            struct.pack_into('<4I', arena, 0xFF400, 0x31534C41, *(values[a] for a in ALIAS_NATIONS))
            for index, (left, right) in enumerate(pairs):
                struct.pack_into('<2I', arena, 0xFF410 + index*8, values[left], values[right])

        if identity.get('restart_club_context'):
            world={r['label']:r for r in restart_rows}
            limits=bytes.fromhex(world['restart-club-limits']['hex'])
            table=struct.unpack('<I',bytes.fromhex(world['restart-league-root']['hex']))[0]
            struct.pack_into('<4I',arena,0xFF260,0x31444C57,struct.unpack_from('<I',limits)[0],struct.unpack_from('<I',limits,12)[0],table)
            clubs=[r for r in restart_rows if r['label'].startswith('restart-world-club-')]
            assert len(clubs)==2
            struct.pack_into('<I',arena,0xFF270,len(clubs))
            for index,row in enumerate(clubs):
                data=bytes.fromhex(row['hex']);nation,league=struct.unpack_from('<II',data,0x53)
                for field in [0x53,0x57,0xCF]:
                    value=struct.unpack_from('<I',data,field)[0]
                    assert value==0 or value in mapping,('Missing raw world pointer',row['label'],hex(value))
                    struct.pack_into('<I',arena,locations[row['address']]+field,mapping.get(value,value))
                def token(label):
                    return mapping[world[label]['address']] if label in world else 0
                struct.pack_into('<5I',arena,0xFF274+index*20,mapping[row['address']],
                    token('restart-world-country-'+hex(nation)),token('restart-world-slot-'+hex(league)),
                    token('restart-world-rating-'+hex(row['address'])),token('restart-world-balance-'+hex(row['address'])))

        if identity.get('restart_domestic_context'):
            domestic={r['label']:r for r in bundle['records'] if r['label'].startswith('restart-domestic-')}
            def domestic_pointer(label):
                return mapping[domestic[label]['address']] if label in domestic else 0
            fixture=domestic['restart-domestic-fixture'];league=domestic['restart-domestic-league'];stats=domestic['restart-domestic-stats']
            assert league['size']==0x40 and domestic['restart-domestic-competition']['size']==0x6b
            assert struct.unpack_from('<I',bytes.fromhex(league['hex']),4)[0]==domestic['restart-domestic-competition']['address']
            for row,offsets in [(league,[4,8]),(stats,[0x0c,0x566]),(domestic['restart-domestic-slot'],[0])]:
                for field in offsets:
                    value=struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                    assert value==0 or value in mapping,('Uncaptured domestic pointer',row['label'],field,hex(value))
                    struct.pack_into('<I',arena,locations[row['address']]+field,mapping.get(value,value))
            count=struct.unpack_from('<I',bytes.fromhex(stats['hex']),0x14)[0]
            assert count<=128
            struct.pack_into('<6I',arena,0xFF700,0x314D4F44,domestic_pointer('restart-domestic-fixture'),
                             domestic_pointer('restart-domestic-league'),domestic_pointer('restart-domestic-stats'),count,domestic_pointer('restart-domestic-cache'))
            for index in range(count):
                struct.pack_into('<I',arena,0xFF718+index*4,domestic_pointer('restart-domestic-row-'+str(index)))

        by_label = {r['label']:r for r in bundle['records']}
        if direction_context:
            root=by_label['direction-human-global'];count=by_label['direction-club-count']
            context_value=struct.unpack('<I',bytes.fromhex(root['hex']))[0]
            assert context_value==0 or context_value in mapping, 'missing direction context record'
            struct.pack_into('<III',arena,0xFF100,0x31524944,mapping.get(context_value,context_value),struct.unpack('<I',bytes.fromhex(count['hex']))[0])
            for label,field in [('direction-human-global',0),('direction-human-context',4)]:
                if label not in by_label:continue
                row=by_label[label];value=struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                struct.pack_into('<I',arena,locations[row['address']]+field,mapping.get(value,value))
        if 'recovery-manager' in by_label:
            def pointer(label):
                return mapping[by_label[label]['address']] if label in by_label else 0
            struct.pack_into('<9I',arena,0xFF010,0x31564352,pointer('recovery-manager'),
                pointer('recovery-count'),pointer('recovery-current'),pointer('recovery-scratch'),
                pointer('injury-classes'),pointer('injury-rows-0'),
                struct.unpack_from('<I',bytes.fromhex(by_label['recovery-manager']['hex']),8)[0]+1,
                pointer('recovery-initialized'))
            struct.pack_into('<I',arena,0xFF034,pointer('recovery-statics'))
            for j in range(40):
                struct.pack_into('<I',arena,0xFF040+j*4,pointer(f'recovery-row-{j}'))
            for row in bundle['records']:
                label = row['label'];at = locations.get(row['address'])
                offsets = [0x61] if label.startswith('staff-') else [0] if label == 'recovery-manager-global' else [4] if label == 'recovery-manager' else []
                for field in offsets:
                    value = struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                    struct.pack_into('<I',arena,at+field,mapping.get(value,value))
        return arena

    first = normalize(before)
    last = normalize(after) if after else b''
    period_context_path = ROOT/'research'/'experiments'/(prefix.name+'-period-context.json')
    if args.live_series and period_context_path.exists():
        context = json.loads(period_context_path.read_text())
        assert context['trace_sha256'] == digest(prefix.with_suffix('.jsonl'))
        assert context['pid'] == identity['probe']['pid']
        records = {row['address']: row for row in context['records']}

        def word(address):
            record = records[address]
            assert record['size'] == 4
            return struct.unpack('<I', bytes.fromhex(record['hex']))[0]

        nation = context['nation']
        special = tuple(word(address) for address in (0x9CF6B0, 0x9CF5D8, 0x9CF548))
        nation_league = word(word(0xAE23D0)+nation*107+0x5D)
        for arena in (first, last):
            if not arena:
                continue
            meta = struct.unpack_from('<I', arena, 0x4792)[0]-0x20000000
            assert 0 <= meta < len(arena)-0x4D
            assert struct.unpack_from('<I', arena, meta)[0] == nation
            assert arena[0xFF350:0xFF368] == bytes(24)
            struct.pack_into('<6I', arena, 0xFF350, 0x31524550, nation, *special, bool(nation_league))
            if 'publication_records' in context:
                captured = before if arena is first else after
                publication = pack_period_publication(context['publication_records'], captured['records'])
                assert arena[0xFF368:0xFF368+len(publication)] == bytes(len(publication))
                arena[0xFF368:0xFF368+len(publication)] = publication
    begin, end = before['entry'], after['entry'] if after else returns[-1]
    assert begin['argument']&255 == 1, 'scenario requires one original loop budget'
    def rng(entry):
        crt, pointer, bias = entry['state']
        delta = pointer-0xAA2454;assert delta%4 == 0 and 0 <= delta//4 < 51000
        return crt, delta//4, bias
    header = struct.pack('<III',0x31504D43 if args.prefix_only else 0x504C4D43,1,1048576)
    checkpoint_caller=identity.get('checkpoint_caller',0)
    assert checkpoint_caller in (0,0x6FB512)
    # CW low16 is preserved; bit31 explicitly qualifies the repeated risk address.
    attempts = identity.get('loop_attempts', 1)
    full_match = args.live_series and identity.get('full_match')
    assert 1 <= attempts <= (1200 if full_match else 165 if args.live_series else 55)
    # Full-match series carry the budget in their sample header.
    encoded_attempts = 0 if full_match else attempts - 1
    row_flags=begin['cw']|(0x02000000 if identity.get('checkpoint_restart_team1') else 0)|(0x04000000 if identity.get('checkpoint_mid_phase') else 0)|(0x08000000 if identity.get('checkpoint_selection_phase4') else 0)|(0x10000000 if identity.get("checkpoint_low_angle") else 0)|(0x20000000 if identity.get("checkpoint_selection") else 0)|(0x80000000 if checkpoint_caller else 0)|(encoded_attempts<<16)|(0x40000000 if identity.get("checkpoint_strong") else 0)
    row = struct.pack('<9I',0,row_flags,*rng(begin),*rng(end),endpoint)
    if 'refresh_context' in before:
        from prepare_loop_refresh_context import prepare_refresh_context
        prepare_refresh_context(prefix, before, first)
    output = prefix.with_suffix('.corpus.bin');output.write_bytes(header+row+first+last)
    draws = [e for e in events if e['event'] == 'rng']
    rng_bytes = bytearray(struct.pack('<I',len(draws)))
    for draw in draws:
        crt, pointer, bias = draw['state']
        pc = {0:24,2:53,3:64}[(draw['cw']>>8)&3]
        rng_bytes += struct.pack('<IIIiI',crt,(pointer-0xAA2454)//4,bias,draw['bound'],pc)
    prefix.with_suffix('.rng.bin').write_bytes(rng_bytes)
    if identity.get('restart_rating_graph') or args.live_series:
        dispatch=bytearray.fromhex(identity['raw_dispatch_hex']);magic,count=struct.unpack_from('<II',dispatch)
        assert magic==0x31474C44 and len(dispatch)==8+count*12
        for j in range(count):
            at,size,value=struct.unpack_from('<III',dispatch,8+j*12)
            if at in identity['dispatch_pointer_fields']:
                assert size==4
                if base<=value<base+65536:normalized=0x20000000+value-base
                else:
                    assert value==0 or value in mapping, ('Untyped diagnostic pointer',hex(value))
                    normalized=mapping.get(value,value)
                struct.pack_into('<I',dispatch,16+j*12,normalized)
        prefix.with_suffix('.dispatch.bin').write_bytes(dispatch)
    sources = [prefix.with_suffix('.'+s) for s in ['input.json','jsonl','identity.json']]
    if args.live_series and period_context_path.exists():
        sources.append(period_context_path)
    if later_alias_context:
        sources.append(alias_context_path)
    sources += [report_path, random_table] if args.prefix_only else [prefix.with_suffix('.'+s) for s in ['output.json','table.bin','cleanup.json']]
    manifest = dict(input_provenance=before.get('provenance',{'kind':'single attached live match' if args.live_series else 'single held live entry'}),format='cm-loop-live-input-v1',label=args.label,entry=begin,exit=end,
        boundary=f'{endpoint:08X}',loop_attempts=attempts,completed_invocations=identity.get('completed_invocations',0),checkpoint_strong=bool(identity.get('checkpoint_strong')),checkpoint_caller=checkpoint_caller,source_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},
        restart_typed_inputs=restart_rows,corpus_sha256=digest(output),rng_sha256=digest(prefix.with_suffix('.rng.bin')),ordered_rng_count=len(draws),pointer_fields=sorted(fields),external_locations=locations,
        limitation='See input_provenance: private execution is not a new live measurement. '+(str(identity.get('completed_invocations',int(endpoint==0)))+' complete root invocation(s); '+('normal return.' if endpoint==0 else 'final invocation stops at a boundary.')+' No 55-unit acceptance.'))
    if args.prefix_only:
        manifest.update(exit_snapshot_present=False, limitation='Live samples and RNG only. No final arena or registry comparison.')
    (ROOT/f'research/experiments/{args.label}-scenario.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print(output)


if __name__ == '__main__':main()
