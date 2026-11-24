#!/usr/bin/env python3
"""Acquire raw loop inputs while all game threads are held at 006B98C0."""
import argparse
import atexit
import hashlib
import json
import struct
import subprocess
import time
from pathlib import Path
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT, WINE, CC, TARGET, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--self-test', action='store_true')
    parser.add_argument('--label', default='loop-live-20261026')
    parser.add_argument('--pid',type=int,help='Select an already verified Windows PID; isolated module and cwd checks still apply')
    parser.add_argument('--until', choices=['list','candidate','offball'], default='list')
    parser.add_argument('--refresh-context', action='store_true', help='Capture full refresh inputs at the held entry, before any root executes')
    parser.add_argument('--recovery', action='store_true', help='Capture recovery dependencies at the held root entry')
    parser.add_argument('--choice',action='store_true',help='Capture complete read-only choice graph at the same held root')
    parser.add_argument('--commentary',action='store_true',help='Capture raw commentary queue and definitions at the same held root')
    parser.add_argument('--direction-context',action='store_true')
    parser.add_argument('--restart-context',action='store_true')
    parser.add_argument('--restart-calendar',action='store_true')
    parser.add_argument('--restart-names',action='store_true',help='Capture both coaches raw names and current-human alias inputs at held roots')
    parser.add_argument('--shot-names',action='store_true',help='Capture raw roster names and the goal-notice literal at held roots')
    parser.add_argument('--restart-domestic',action='store_true',help='Capture raw league standings graph at both held roots')
    parser.add_argument('--restart-world',action='store_true',help='Capture club/world/story dependencies without requiring a half-time series')
    parser.add_argument('--coach-league',action='store_true',help='Capture full raw league policy graph at held roots')
    parser.add_argument('--coach-history',action='store_true',help='Capture raw coach history count, manager, player indices and six history kinds at the held root')
    parser.add_argument('--coach-season-context',action='store_true',help='Capture raw coach league-policy season flags and conditional fourteen-byte table')
    parser.add_argument('--story-registry',action='store_true',help='Capture the complete raw23-byte story registry at held roots in a separate packet')
    parser.add_argument('--formation-context',action='store_true',help='Capture raw formation template banks and mutable statistics at both held roots')
    parser.add_argument('--publication-context',action='store_true',help='Capture raw final-publication switch and list at both held roots; included by --full-match')
    parser.add_argument('--league-publication-context',action='store_true',help='Also capture raw B74318 and nine competition classification IDs; included by --full-match')
    parser.add_argument('--league-terminal-context',action='store_true',help='Capture raw004B0700/006854A0 competition, league and first-club inputs at both held roots; included by --full-match')
    parser.add_argument('--event-registry',action='store_true',help='Capture the mutable event list at both held roots')
    parser.add_argument('--late-calendar',action='store_true',help='Also read the held competition calendar blocks for eligibility')
    parser.add_argument('--series-units', type=int, choices=range(1,166), metavar='1..165')
    parser.add_argument('--entry-timeout', type=int, default=540, help='seconds to wait for the first root entry')
    parser.add_argument('--series-start-clock', type=int, choices=range(1101), metavar='0..1100',
                        help='Hold the first ordinary root at or after this match clock')
    parser.add_argument('--through-half-time', action='store_true',
                        help='Keep tracing through half-time and capture the first return after restart')
    parser.add_argument('--full-match', action='store_true',
                        help='Capture from kickoff through half-time to the terminal return')
    parser.add_argument('--half-time-entry', action='store_true',
                        help='In a half-time series, start when the period deadline is reached')
    args = parser.parse_args()
    assert args.pid is None or args.pid>0
    if args.refresh_context:
        assert args.until == "offball", "--refresh-context requires --until offball"
    if args.full_match:
        args.coach_season_context = True
        args.publication_context = True
        args.league_publication_context = True
        args.league_terminal_context = True
        if args.series_units is not None or args.series_start_clock is not None or args.through_half_time or args.half_time_entry:
            parser.error('--full-match supplies its own root limit, clock and half-time behavior')
        args.series_units = 1200
        args.until = 'offball'
        args.through_half_time = args.event_registry = True
        args.recovery = args.choice = args.commentary = True
        args.direction_context = args.restart_calendar = True
        args.formation_context = True
        args.entry_timeout = max(args.entry_timeout, 7200)
    if args.league_publication_context:
        args.publication_context = True
    assert args.series_units is None or args.until=='offball'
    assert args.series_start_clock is None or args.series_units
    assert not args.event_registry or args.series_units
    if args.through_half_time and (not args.event_registry or (args.series_units or 0) < 2):
        parser.error('--through-half-time requires a series of at least two roots with --event-registry')
    if args.half_time_entry and not args.through_half_time:
        parser.error('--half-time-entry requires --through-half-time')
    if args.through_half_time:
        args.restart_context = True
    assert not args.restart_calendar or args.restart_context
    assert not args.restart_domestic or args.restart_world
    assert not args.commentary or args.choice
    assert not args.choice or args.recovery
    assert not args.recovery or args.until == 'offball'
    assert args.label.replace('-', '').isalnum()
    exe = ROOT/'build/trace-loop-entry.exe'
    sources = ['tools/runtime_probe/trace_loop_entry.c', 'tools/runtime_probe/trace_match.c',
               'tools/runtime_probe/main.c', 'tools/runtime_probe/run_loop_entry_capture.py','tools/runtime_probe/capture_choice_input.py','tools/runtime_probe/capture_commentary_input.py','tools/runtime_probe/capture_loop_input.py','tools/runtime_probe/capture_direction_context.py','tools/runtime_probe/capture_restart_context.py']
    if args.through_half_time or args.restart_world:
        sources += ['tools/runtime_probe/capture_restart_club_context.py',
                    'tools/runtime_probe/capture_restart_story_context.py',
                    'research/structures/club-alias-table.json']
    if args.restart_names:
        sources += ['tools/runtime_probe/capture_restart_name_context.py']
    if args.shot_names:
        sources += ['tools/runtime_probe/capture_shot_name_context.py']
    if args.restart_domestic:
        sources += ['tools/runtime_probe/capture_restart_domestic_context.py']
    if args.coach_league:
        sources += ['tools/runtime_probe/capture_coach_league_context.py']
    if args.coach_history:
        sources += ['tools/runtime_probe/capture_coach_history_context.py']
    if args.coach_season_context:
        sources += ['tools/runtime_probe/capture_coach_season_context.py']
    if args.story_registry:
        sources += ['tools/runtime_probe/capture_story_registry_context.py']
    if args.formation_context:
        sources += ['tools/runtime_probe/capture_coach_formation_context.py']
    if args.publication_context:
        sources += ['tools/runtime_probe/capture_publication_context.py']
    if args.league_terminal_context:
        sources += ['tools/runtime_probe/capture_league_terminal_context.py']
    if args.late_calendar:
        sources += ['tools/runtime_probe/capture_decision_full_input.py']
    if args.refresh_context:
        sources += ['tools/runtime_probe/capture_loop_refresh_context.py',
                    'tools/runtime_probe/build_refresh_input.py', 'tools/runtime_probe/capture_session.py',
                    'tools/runtime_probe/capture_links.py', 'tools/runtime_probe/capture_context.py']
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', '-Wl,--disable-dynamicbase', '-Wl,--no-insert-timestamp',
         sources[0], '-lpsapi', '-o', str(exe)])
    hashes = {p:digest(ROOT/p) for p in sources}
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    win = lambda p:'Z:'+str(p).replace('/', '\\')
    test_path = (ROOT/'build/loop-entry-series-tracer-self-test.json' if args.series_units
                 else ROOT/'research/experiments/loop-entry-tracer-self-test.json')
    if args.self_test:
        trace = ROOT/'build/loop-entry-engine-self-test.jsonl'
        run(wine+[str(exe), '--self-test', win(trace)])
        rows = [json.loads(s) for s in trace.read_text().splitlines()]
        assert rows[-1] == dict(event='finished', error=0, fixture_hits=16, completed=0, exit_code=0)
        test_path.write_text(json.dumps(dict(engine_fixture_hits=16, child_exit=0,
            sources_sha256=hashes, exe_sha256=digest(exe),
            limitation='Tests inherited breakpoint engine; does not test live entry/exit graph or game equality.'), indent=2)+'\n')
        print('breakpoint engine self-test: 16 hits, detached child exit=0')
        return
    tested = json.loads(test_path.read_text())
    assert tested['sources_sha256'] == hashes and tested['exe_sha256'] == digest(exe)
    assert all(digest(ROOT/p) == TARGET for p in ['game/cm0102.exe','build/runtime-game/cm0102.exe'])
    probe_command=wine+[str(ROOT/'build/runtime_probe.exe')]+([str(args.pid)] if args.pid is not None else [])
    probe = json.loads(run(probe_command))
    if args.pid is not None:assert probe['pid']==args.pid
    assert isolated_paths(probe, 'cm-analysis')
    prefix = ROOT/'build'/args.label
    trace, arm = prefix.with_suffix('.jsonl'), prefix.with_suffix('.arm')
    assert not trace.exists() and not arm.exists()
    endpoint = dict(list=0x5b57c0,candidate=0x6bc030,offball=0x7103e0)[args.until]
    identity=dict(probe=probe, endpoint=0 if args.series_units else endpoint, target_sha256=TARGET, sources_sha256=hashes)
    if args.pid is not None:identity['explicit_pid']=args.pid
    if args.series_units:
        identity.update(formatter_widths=True,full_player_records=True)
    if args.through_half_time:identity['through_half_time']=True
    if args.half_time_entry:identity['half_time_entry']=True
    if args.full_match:identity['full_match']=True
    if args.refresh_context:identity['refresh_context']=True
    if args.coach_history:identity['coach_history']=True
    if args.coach_season_context:identity['coach_season_context']=True
    if args.story_registry:identity['story_registry']=True
    if args.formation_context:identity['formation_context']=True
    if args.publication_context:identity['publication_context']=True
    if args.league_publication_context:identity['league_publication_context']=True
    if args.league_terminal_context:identity['league_terminal_context']=True
    if args.coach_league:identity['coach_league']=True
    if args.shot_names:identity['shot_names']=True
    prefix.with_suffix('.identity.json').write_text(json.dumps(identity,indent=2)+'\n')
    options=[] if args.until=='list' else [hex(endpoint)]
    if args.series_units:options+=['--series',str(args.series_units)]
    if args.series_start_clock is not None or args.through_half_time:
        options.append(str(args.series_start_clock or 0))
    if args.full_match:
        options.append('--full-match')
    elif args.through_half_time:
        options.append('--half-time-entry' if args.half_time_entry else '--through-half-time')
    process = subprocess.Popen(wine+[str(exe), '--attach', str(probe['pid']), str(probe['threads'][0]['tid']), win(arm), win(trace), 'confirmed-isolated-copy']+options)
    print(f'Attached unarmed; arm only after GUI match verification: {arm}',flush=True)
    reader = Reader(wine, probe['pid'])
    def release_on_error():
        if process.poll() is None:
            Path(str(trace)+'.cancel').touch()
            try:
                process.wait(timeout=30)
            except subprocess.TimeoutExpired:
                print('ERROR: tracer did not confirm cancellation; verify instructions before continuing.',flush=True)
    atexit.register(release_on_error)


    def wait(phase):
        ready = Path(str(trace)+'.'+phase+'.ready')
        start = time.monotonic()
        while not ready.exists() or not ready.stat().st_size:
            assert process.poll() is None, f'tracer exited {process.returncode}'
            assert time.monotonic()-start < args.entry_timeout, 'entry/exit timeout'
            time.sleep(.05)
        return json.loads(ready.read_text())

    entry = wait('entry')
    from capture_loop_input import capture_event_registry, collect_loop_input
    bundle=collect_loop_input(reader,entry,args,wine,probe,prefix)
    if args.late_calendar:
        from capture_decision_full_input import capture_full
        late_bundle,_=capture_full(wine,probe['pid'],dict(entry,code_base=0x400000),late=True,all_sources=True)
        bundle['late_calendar_blocks']=late_bundle['late_calendar_blocks']
        bundle['late_record5c']=late_bundle.get('late_record5c')
    if args.event_registry:
        bundle['event_registry']=capture_event_registry(reader)
    base=entry['match'];rows=bundle['records'];readonly=bundle['readonly_records']
    prefix.with_suffix('.input.json').write_text(json.dumps(bundle,separators=(',',':'))+'\n')
    Path(str(trace)+'.entry.ack').touch()
    exit_row = wait('exit');assert exit_row['match'] == base
    after = reader.read([(r['label'],r['address'],r['size']) for r in rows])
    assert reader.read([(r['label'],r['address'],r['size']) for r in after]) == after
    readonly_after=reader.read([(r['label'],r['address'],r['size']) for r in readonly]) if readonly else []
    changes = [new for old, new in zip(readonly, readonly_after) if old['hex'] != new['hex']]
    if not args.series_units:
        assert not changes, 'read-only choice input changed during root prefix'
    output = dict(entry=exit_row,records=after)
    if args.coach_season_context:
        from capture_coach_season_context import write_coach_season_context
        raw_after=b''.join(bytes.fromhex(r['hex'])for r in after if r['label'].startswith('match-'))
        output['coach_season_context']=write_coach_season_context(reader,exit_row,prefix,'output',raw_after)
    if changes:
        output['readonly_changes'] = changes
        print(f'{len(changes)} presumed read-only records changed; raw exit data retained', flush=True)
    if args.event_registry:
        output['event_registry']=capture_event_registry(reader)
    if args.story_registry:
        from capture_story_registry_context import write_story_registry_context
        output['story_context']=write_story_registry_context(reader,exit_row,prefix,'output')
    if args.formation_context:
        from capture_coach_formation_context import write_coach_formation_context
        output['formation_context']=write_coach_formation_context(reader,exit_row,prefix,'output')
    if args.publication_context:
        from capture_publication_context import write_publication_context
        raw_after=b''.join(bytes.fromhex(r['hex']) for r in after if r['label'].startswith('match-'))
        output['publication_context']=write_publication_context(reader,exit_row,prefix,'output',raw_after,league=args.league_publication_context)
    prefix.with_suffix('.output.json').write_text(json.dumps(output,separators=(',',':'))+'\n')
    Path(str(trace)+'.exit.ack').touch()
    assert process.wait(timeout=30) == 0
    fixed_sites=[('root',0x6b98c0,1),('return' if args.series_units else 'link',0x6b573b if args.series_units else endpoint,1),('rng',0x90cfc0,1)]
    expected=['81','3c' if args.series_units else '0f' if args.until=='list' else '83','51']
    if args.series_units:
        fixed_sites.extend([('action',0x6fad40,1),('formatter-width-p1',0x6d7d91,1),('formatter-width-p2',0x6d7f0c,1)])
        expected.extend(['81','83','83'])
    restored = reader.read(fixed_sites)
    assert [r['hex'] for r in restored] == expected
    table_rows = reader.read([(f'table-{o}',0xaa2454+o,min(4096,204000-o)) for o in range(0,204000,4096)])
    prefix.with_suffix('.table.bin').write_bytes(b''.join(bytes.fromhex(r['hex']) for r in table_rows))
    prefix.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored=restored, probe=json.loads(run(probe_command))),indent=2)+'\n')
    if args.series_units:
        events=[json.loads(line) for line in trace.read_text().splitlines()]
        entries=[e for e in events if e['event']=='root_entry']
        returns=[e for e in events if e['event']=='root_return']
        assert [r['root'] for r in entries]==[r['root'] for r in returns]==list(range(len(returns)))
        samples=[e for e in events if e['event'] in ('root_entry','root_return')]
        for sample in samples:
            players=bytes.fromhex(sample['players'])
            assert len(players)==40*446
            assert players[0x10a::446]==bytes.fromhex(sample['p10a'])
        def player_block(records):
            raw=b''.join(bytes.fromhex(row['hex']) for row in records if row['label'].startswith('match-'))
            assert len(raw)==65536
            return raw[0x4796:0x4796+40*446]
        assert bytes.fromhex(entries[0]['players'])==player_block(rows)
        assert bytes.fromhex(returns[-1]['players'])==player_block(after)
        actions={e['serial']:e for e in events if e['event']=='action_entry'}
        outcomes={e['serial']:e for e in events if e['event']=='action_return'}
        assert all(actions[serial]['command']==11 and actions[serial]['actor']==row['actor']
                   for serial,row in outcomes.items())
        links=[]
        following=None
        for event in reversed(events):
            if event['event']=='action_entry':
                following=event
            elif event['event']=='action_return' and following is not None:
                links.append(dict(entry=actions[event['serial']],outcome=event,next_action=following))
        links.reverse()
        outside=sum(e['event']=='outside_rng' for e in events)
        identity.update(loop_attempts=len(entries),completed_invocations=len(returns),requested_invocations=args.series_units,
                        source_kind='single attached live match',outside_rng=outside)
        prefix.with_suffix('.identity.json').write_text(json.dumps(identity,indent=2)+'\n')
        report=dict(requested=args.series_units,returns=len(returns),ordinary_returns=sum(e['value']==1 for e in returns),
                    full_player_samples=len(samples),full_player_bytes_per_sample=40*446,
                    continuous_rng_between_roots=all(a['state']==b['state'] for a,b in zip(returns,entries[1:])),
                    rng=sum(e['event']=='rng' for e in events),outside_rng=outside,
                    clock=[entries[0]['clock'],returns[-1]['clock']],periods=sorted({e['period'] for e in entries+returns}),
                    action11_entries=sum(e['command']==11 for e in actions.values()),action11_returns=len(outcomes),
                    action11_with_next=links,restored=len(restored),trace_sha256=digest(trace))
        if changes:
            report['readonly_changes'] = [row['label'] for row in changes]
        prefix.with_suffix('.series.json').write_text(json.dumps(report,indent=2)+'\n')
        print({k:v for k,v in report.items() if k!='action11_with_next'},flush=True)
    print(f'entry/exit captured with repeated physical reads; restored={len(restored)}/{len(restored)}',flush=True)


if __name__ == '__main__':
    main()
