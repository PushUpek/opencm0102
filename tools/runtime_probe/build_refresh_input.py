#!/usr/bin/env python3
"""Adapt the verified capture to explicit refresh API values; no process access."""
import json
import math
import struct
from capture_context import TABLE_BYTES, TABLE_HASH
from capture_records import u32
from capture_session import i32
from run import ROOT, digest


def s8(data, offset):
    return struct.unpack_from('<b', data, offset)[0]


def s16(data, offset):
    return struct.unpack_from('<h', data, offset)[0]


def make_bundle(prefix, groups, reports, expected_cases=22, include_bench=False):
    raw = [{r['label']: bytes.fromhex(r['hex']) for r in group} for group in groups]
    baseline, session, links, context = raw
    limits = reports['session']['values']['limits']
    modern_club = limits['clubs'] - 2 * limits['extra_clubs']
    fixture = baseline['match_record']
    clubs, managers = [], []
    human_states = [dict(excluded_9ace=0, blocked_9a01=0) for _ in range(reports['session']['values']['session_count'])]
    for side in range(2):
        club = baseline[f'club_{side}']
        assert i32(club) < modern_club, 'Affiliate clubs require the graph adapter'
        human = session.get(f'human_{side}')
        clubs.append(dict(id=i32(club), has_human=human is not None,
                          human_staff_id=i32(human) if human else 0))
        state = session.get(f'session_{side}')
        if state:
            index = i32(human) - limits['staff'] + 16
            assert 0 <= index < len(human_states)
            human_states[index] = dict(excluded_9ace=i32(state, 0xcd), blocked_9a01=i32(state))
        manager = session.get(f'manager_data_{side}')
        managers.append(dict(present=manager is not None, field_04=s16(manager, 4) if manager else 0,
                             field_21=s8(manager, 0x21) if manager else 0))
    positions = dict(tactics=[], slot_flags=[], counters=[prefix[0xaf], prefix[0xb0]])
    for side in range(2):
        positions['tactics'].append(dict(first=list(struct.unpack_from('<11H', prefix, 0x930f + side * 0x18e3)),
                                         second=list(struct.unpack_from('<11H', prefix, 0x9330 + side * 0x18e3))))
        positions['slot_flags'].append(list(struct.unpack_from('<11Q', prefix, 0xaa6d + side * 0x18e3)))
    rows = []
    for selector in reports['session']['values']['selectors']:
        rows.append(dict(index=selector['row'], value=dict(staff_indices=selector['staff_indices'], target_id=selector['target_id'])))
    ids = [dict(index=int(label[9:]), value=i32(data)) for label, data in session.items() if label.startswith('staff_id_')]
    routes = {c['player_index']: c for c in reports['links']['values']['cases']}
    today_day, today_year = struct.unpack('<hH', links['current_date'])
    # Match the verified raw-date helper, including its asymmetric year loops.
    def date_difference(staff):
        day, year = struct.unpack_from('<hH', staff, 0x3e)
        result = today_day - day
        year_days = lambda y: 366 if y % 4 == 0 and (y % 100 != 0 or y % 400 == 0) else 365
        if today_year < year:
            result -= sum(year_days((y - 1) & 65535) for y in range(today_year, year))
        elif today_year > year:
            result += sum(year_days(y) for y in range(year, today_year))
        return result
    def source(index):
        staff, player, club = baseline[f'staff_{index}'], baseline[f'player_{index}'], baseline[f'club_{index // 20}']
        route = routes[index]
        assert route['route'] in ('direct', 'staff threshold')
        link_index = route['direct_link_index']
        link = links[f'link_{link_index}'] if link_index is not None else None
        adjustment = (link[0x4f] & 15) - 10 if link else 0
        return dict(link_adjustment=adjustment, player_0d=s16(player, 0xd), club_80=s16(club, 0x80),
                    has_link=link is not None, link_44=s8(link, 0x44) if link else 0,
                    packed_4f=link[0x4f] if link else 0, modern_club=i32(club) >= modern_club,
                    staff_22=staff[0x22], date_difference=date_difference(staff), player_2f=s8(player, 0x2f))
    players, identities = [[{} for _ in range(20)] for _ in range(2)], [[0] * 20 for _ in range(2)]
    for record in groups[0]:
        if not record['label'].startswith('staff_'):
            continue
        index = int(record['label'][6:])
        side, entry = divmod(index, 20)
        staff, player = baseline[f'staff_{index}'], baseline[f'player_{index}']
        off = 0x4796 + index * 0x1be
        slot = s8(prefix, off + 0x19)
        first = positions['tactics'][side]['first'][slot] if 0 <= slot < 11 else 0
        players[side][entry] = dict(source=source(index), player_05=s16(player, 5), player_39=s8(player, 0x39),
                                    player_44=s8(player, 0x44), age=s8(staff, 0x18), staff_59=s8(staff, 0x59),
                                    staff_5b=s8(staff, 0x5b), first_mask=first)
        identities[side][entry] = record['address']
    competition = context.get('fixture_competition')
    competition_pointer = u32(fixture, 0x14)
    cases = []
    for index in sorted(routes):
        side = index // 20
        staff, player, club = baseline[f'staff_{index}'], baseline[f'player_{index}'], baseline[f'club_{side}']
        off = 0x4796 + index * 0x1be
        obj = prefix[off:off + 0x1be]
        slot = s8(obj, 0x19)
        if slot < 0:
            if not include_bench:
                continue  # Historical bundles contain only active callers.
            assert slot == -1, 'Only unplayed reserves have deferred slot inputs'
        assert slot < 11 and obj[0x27] == side
        # A reserve template has no current role. loop_refresh_player requires
        # an active slot and binds both fields from the actual runtime tactic
        # before calling the refresh API; zero here is an unused placeholder.
        first = positions['tactics'][side]['first'][slot] if slot >= 0 else 0
        src = source(index)
        database = links.get(f'database_{i32(staff)}')
        link_index = routes[index]['direct_link_index']
        link = links.get(f'link_{link_index}') if link_index is not None else None
        current = dict(player_05=s16(player, 5), player_07=s16(player, 7), player_0d=s16(player, 0xd),
                       modern_record=i32(staff) >= limits['staff'], related_modern=i32(context[f'related_club_{index}']) >= modern_club,
                       database_byte=database[0xa] if database else 0, field_100=s8(obj, 0x100), player_21=s8(player, 0x21),
                       field_17=s8(obj, 0x17), field_118=s8(obj, 0x118), field_119=s8(obj, 0x119),
                       link_adjustment=src['link_adjustment'], first_mask=first, has_record=True,
                       has_competition=competition is not None, record_type=fixture[0x3a],
                       competition_value=s16(competition, 0x69) if competition else 0,
                       staff_age=s8(staff, 0x18), staff_5a=s8(staff, 0x5a), player_0f=s8(player, 0xf))
        x = dict(side=side, alternate=fixture[0x40 + side] == 0, current=current,
                 field_33=s16(obj, 0x33), field_31=s16(obj, 0x31), team_field_1ce=s16(prefix, 0x1ce + side * 2),
                 staff_58=s8(staff, 0x58), staff_5b=s8(staff, 0x5b), player_2c=s8(player, 0x2c),
                 counter=s8(prefix, 0x1ad + side), match_phase=prefix[0])
        post = dict(staff_id=i32(staff), staff_limit=limits['staff'], database_0a=database[0xa] if database else 0,
                    staff_5b=s8(staff, 0x5b), staff_5a=s8(staff, 0x5a), age=s8(staff, 0x18), has_link=link is not None,
                    link_flags=u32(link, 0x45) if link else 0, link_44=s8(link, 0x44) if link else 0,
                    has_other=u32(staff, 0x61) != 0, other_44=s8(player, 0x44), other_0b=s16(player, 0xb), club_80=s16(club, 0x80))
        relations = session.get(f'relations_{index}')
        relation_value = {label: list(struct.unpack_from('<3I', relations, offset)) for label, offset in
                          [('club_04', 4), ('club_10', 0x10), ('manager_1c', 0x1c), ('manager_28', 0x28)]} if relations else {}
        manager_data = session.get(f'manager_data_{side}')
        attributes = list(player[0xf:0x1b])
        assert all(v <= 20 for v in attributes)
        field4d = struct.unpack_from('<f', obj, 0x4d)[0]
        assert math.isfinite(field4d)
        cases.append(dict(index=index, x=x, working=dict(skill=s8(player, 0x1e), player=dict(slot=slot, alternate_slot=s8(obj, 0x1a), side=side)),
                          skills=list(struct.unpack('<70b', player)), player_0d=s16(player, 0xd), player_12=player[0x12],
                          manager_0e=s8(manager_data, 0xe) if manager_data else 0,
                          context71=dict(mode=s8(prefix, 1), skill1b=s8(player, 0x1b), player44=s8(player, 0x44), player3d=s8(player, 0x3d)),
                          d5=dict(skill3c=s8(player, 0x3c), competition_matches=bool(competition_pointer and u32(baseline['club_0'], 0x57) == competition_pointer), category=current['competition_value']),
                          f5=dict(special_competition=bool(competition and i32(competition) == i32(context['special_competition_id'])), player11=s8(player, 0x11), player13=s8(player, 0x13), player14=s8(player, 0x14), player15=s8(player, 0x15)),
                          post=post, staff57=s8(staff, 0x57), staff5d=s8(staff, 0x5d), other0d=s16(player, 0xd),
                          has_relations=relations is not None, relations=relation_value,
                          relation_context=dict(side=side, staff59=s8(staff, 0x59), staff5b=s8(staff, 0x5b),
                                                clubs=[u32(fixture, 0x1c), u32(fixture, 0x20)], managers=[u32(prefix, 0x904d), u32(prefix, 0x911d)]),
                          balance=dict(present=link is not None, denominator=i32(link, 0xc) if link else 0,
                                       negative=i32(link, 0x10) if link else 0, positive=i32(link, 0x14) if link else 0),
                          penalty=dict(attributes=attributes, tactical_flag=bool(slot >= 0 and positions['slot_flags'][side][slot] & 0x200000), team_counter=positions['counters'][side]),
                          field4d=field4d))
    assert expected_cases is None or len(cases) == expected_cases
    table_bytes = b''.join(context[f'random_table_{offset}'] for offset in range(0, TABLE_BYTES, 4096))
    return dict(limits=limits, clubs=clubs, managers=managers, human_states=human_states, positions=positions,
                rows=rows, staff_ids=ids, players=players, identities=identities,
                random=reports['context']['values']['random'], table=list(struct.unpack('<51000i', table_bytes)),
                record40=fixture[0x40], record41=fixture[0x41], cases=cases)


def main():
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    capture = json.loads(capture_path.read_text())
    assert digest(ROOT / 'build/live-match-prefix.bin') == capture['output_sha256']
    reports, groups, report_hashes = {}, [], {}
    for name in ('records', 'session', 'links', 'context'):
        path = ROOT / f'research/experiments/live-match-{name}-result.json'
        report = json.loads(path.read_text())
        assert report['capture_report_sha256'] == digest(capture_path)
        raw = ROOT / f'build/live-match-{name}.json'
        assert digest(raw) == report['output_sha256']
        reports[name], report_hashes[name] = report, digest(path)
        groups.append(json.loads(raw.read_text()))
    assert reports['context']['prior_report_hashes'] == {k: v for k, v in report_hashes.items() if k != 'context'}
    bundle = make_bundle((ROOT / 'build/live-match-prefix.bin').read_bytes(), groups, reports)
    source_report_path = ROOT / 'research/experiments/live-refresh-source-result.json'
    source_report = json.loads(source_report_path.read_text())
    assert source_report['links_report_sha256'] == report_hashes['links']
    bundle['source_checks'] = [dict(index=player['player_index'], precision=mode['precision'],
                                     expected_source=mode['source'], expected_adjustment=mode['adjustment'])
                               for player in source_report['observed'] for mode in player['modes']]
    assert len(bundle['source_checks']) == 93
    output = ROOT / 'build/live-refresh-input.json'
    output.write_text(json.dumps(bundle, separators=(',', ':'), allow_nan=False) + '\n')
    result = {'capture_reports_sha256': report_hashes, 'source_replay_report_sha256': digest(source_report_path),
              'output_sha256': digest(output), 'starting_players': 22,
              'table_sha256': TABLE_HASH, 'sources_sha256': {p: digest(ROOT / p) for p in
                  ['tools/runtime_probe/build_refresh_input.py', 'tools/runtime_probe/capture_context.py',
                   'tools/runtime_probe/capture_session.py', 'tools/runtime_probe/capture_records.py']},
              'limitations': ['Value adapter for this regular-club snapshot; no affiliate graph',
                              'Call argument update_state is deliberately left to the replay runner',
                              'PRNG state is the observed pre-kickoff state, not a traced refresh-entry state',
                              'Bundle creation alone does not verify output against original instructions']}
    (ROOT / 'research/experiments/live-refresh-input-result.json').write_text(json.dumps(result, indent=2) + '\n')
    print('adapted starting_players=22')


if __name__ == '__main__':
    main()
