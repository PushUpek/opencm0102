#!/usr/bin/env python3
"""Ten active-type81 domains with real guarded player helpers and RNG."""
import json, re, struct, subprocess
from collections import Counter
from run import ROOT, TARGET, CC, WINE, ODIN, digest, run
from run_notify_reaction_club import audit_relations, read_va
from run_notify_reaction_batch import audit_lookup

PREFIX, ROW, CASES = 204012, 1686, 10240
NAMES = ['flag_20000', 'flag_20', 'flag_40', 'combined_flags_schedule_cleanup',
         'signed_morale_clamps_without_flag_removal', 'active_manager_relations',
         'signed_aux_word_threshold', 'four_attribute_choices', 'player_equals_aux',
         'long_rng_trace_and_refills']


def audit_player():
    data = json.loads((ROOT/'research/functions/notify-active-player-static.json').read_text())
    pe = (ROOT/'game/cm0102.exe').read_bytes()
    assert digest(ROOT/'game/cm0102.exe') == TARGET == data['target_sha256']
    relocs, count = set(), 0
    for start, block in data['functions'].items():
        out = subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump',
            '-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',
            f"--stop-address=0x{block['end']}",str(ROOT/'game/cm0102.exe')],text=True)
        decoded = {f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines()
                   if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert decoded == {i['address']:i['bytes'] for i in block['items']}
        for i in block['items']:
            raw = bytes.fromhex(i['bytes'])
            assert raw == read_va(pe,int(i['address'],16),len(raw))
            if i['instruction'].startswith(('call','j')):
                continue
            for token in re.findall(r'0x([0-9a-f]+)',i['instruction']):
                address = int(token,16)
                if 0x400000 <= address < 0xe00000:
                    offset = raw.find(address.to_bytes(4,'little'))
                    if offset >= 0:
                        relocs.add((int(i['address'],16)+offset,address))
        count += len(decoded)
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs)) == (ROOT/'tools/penalty_oracle/notify_active_player_relocations.inc').read_text()
    return dict(instructions=count,relocations=len(relocs),independent_decoder_and_pe_bytes=True,
                reached_player_update_domain='player+35 low6bits=5; real lookup and AE1080 cache, then original early return',
                full_player_update_graph_ported=False)


def main():
    static = dict(relations=audit_relations(),lookup=audit_lookup(),player=audit_player())
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function',
         '-Wno-misleading-indentation','-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/notify_reaction_active.c','-o','build/notify_reaction_active_oracle.exe'])
    paths = [ROOT/'build'/f'notify-reaction-active-{s}.bin' for s in ['original','repeat']]
    win = lambda p:'Z:'+str(p).replace('/','\\')
    for path in paths:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
             'build/notify_reaction_active_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
    raw = paths[0].read_bytes()
    assert len(raw) == PREFIX+CASES*ROW and raw == paths[1].read_bytes()
    assert raw[12:PREFIX] == read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_notify_reaction_active','-o:none','-out:build/check_notify_reaction_active'])
    checker = ROOT/'build/check_notify_reaction_active'
    output,_ = run([str(checker),str(paths[0])])
    groups, selected, representatives = [Counter() for _ in NAMES], set(), {}
    max_draws, refill_sites, words = 0, set(), set()
    signed = lambda x:x-256 if x>=128 else x
    for k in range(CASES):
        row = raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW]
        scenario = struct.unpack_from('<I',row,1594)[0]
        assert scenario == k//1024
        active = struct.unpack_from('<10I',row,1614)
        after = struct.unpack_from('<8I',row,1654)
        n, helpers = struct.unpack_from('<II',row,64)
        reaction, effect = struct.unpack_from('<ii',row,433)
        ident = struct.unpack_from('<I',row,12)[0]
        assert effect == 1 and struct.unpack_from('<I',row,1602)[0] == k%8
        c = groups[scenario]
        c['cases'] += 1;c['draws'] += n;c['removed_flags'] += (active[0]^after[5]).bit_count()
        c[f'reaction_{reaction}'] += 1;c[f'helper_{helpers:x}'] += 1
        c['morale_changed'] += after[3] != active[2]
        c['source_relation_changes'] += row[1498:1522] != row[1546:1570]
        max_draws = max(max_draws,n)
        assert after[6] == int(after[7]!=0)
        keys = [(scenario,'helpers',helpers),(scenario,'removed',after[7])]
        current_masks = [1 if active[0]&0x20000 else 0,2 if active[0]&0x20 else 0,3 if active[0]&0x40 else 0]
        removed_order = [int(x) for x in f'{after[7]:x}'] if after[7] else []
        assert removed_order == sorted(set(removed_order)) and all(x in current_masks for x in removed_order)
        schedule = 614+248+ident*79
        clean_a = struct.unpack_from('<I',row,schedule+0x27)[0] == 0xffffffff
        clean_b = struct.unpack_from('<I',row,schedule+0x3b)[0] == 0xffffffff
        c['schedule_a_cleared'] += clean_a;c['schedule_b_cleared'] += clean_b
        if active[6] == active[7] and clean_a:
            assert not clean_b
            c['same_mask_first_pair_only'] += 1
            keys.append((scenario,'schedule_priority',0))
        for j in range(n):
            site,bound,result,before,last = struct.unpack_from('<IiiII',row,72+j*20)
            if bound == 0:
                assert result == 0 and before == last
                c['zero_bound_no_advance'] += 1
            if site == 0x631107 and result != 0 and after[7] == 0:
                c['morale_without_removed_flag'] += 1
                if signed(active[2])+15 < -100:
                    c['lower_morale_clamp'] += 1
                if signed(active[2])+15 > 100:
                    c['upper_morale_clamp'] += 1
            if site == 0x6311fb and scenario == 6:
                words.add(active[4])
                c['negative_aging_bound'] += bound<0
            if site == 0x631216:
                c[f'attribute_choice_{result}'] += 1
                keys.append((scenario,'choice',result))
            if site == 0x547ab2:
                c[f'nested_relation_choice_{result}'] += 1
                keys.append((scenario,'nested_relation',result))
            if before == 50999 and last == 0:
                c[f'refill_{site:08x}'] += 1
                refill_sites.add(site);keys.append((scenario,'refill',site))
        if scenario == 8:
            assert after[3] == after[4]
            c['aliased_morale_changes'] += after[3] != active[2]
        for key in keys:
            if key not in representatives:
                representatives[key] = k;selected.add(k)
    assert all(c['cases'] == 1024 for c in groups)
    for c in groups[:3]:
        assert c['removed_flags'] and c['reaction_0'] and c['reaction_2']
    assert groups[3]['same_mask_first_pair_only'] and groups[3]['schedule_a_cleared'] and groups[3]['schedule_b_cleared']
    assert groups[4]['lower_morale_clamp'] and groups[4]['upper_morale_clamp'] and groups[4]['morale_without_removed_flag']
    assert groups[5]['source_relation_changes'] and all(groups[5][f'nested_relation_choice_{v}'] for v in range(3))
    assert words == {0,7250,7251,32767,32768,65535} and groups[6]['negative_aging_bound']
    assert all(groups[7][f'attribute_choice_{v}'] for v in range(4))
    assert groups[8]['aliased_morale_changes'] and max_draws == 12 and len(refill_sites) >= 10
    tests = []
    for k in sorted(selected):
        row = raw[PREFIX+k*ROW:]
        ident = struct.unpack_from('<I',row,12)[0];schedule = 614+248+ident*79
        offsets = [48,52,56,60,64,68,433,437,1602]
        offsets += list(range(1654,1686,4)) + list(range(1546,1594,4))
        offsets += [schedule+v for v in [0,12,0x27,0x37,0x3b,0x4b]]
        offsets += [72,76,80,84,88]
        # All fields of an actual last draw, including records past the old8 limit.
        n = struct.unpack_from('<I',row,64)[0]
        offsets += list(range(72+(n-1)*20,72+n*20,4))
        tests.extend((k,off) for off in set(offsets))
    tests.extend((0,392+j) for j in range(222))
    bad = ROOT/'build/notify-reaction-active-mutated.bin'
    for k,offset in tests:
        modified = bytearray(raw);modified[PREFIX+k*ROW+offset] ^= 1
        bad.write_bytes(modified)
        result = subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert result.returncode == 3,(k,offset,result.stdout,result.stderr)
    sources = ['src/sim/records/notify_reaction_active.odin','src/sim/records/notify_message.odin',
               'src/sim/random/stream.odin','src/sim/random/traced.odin','src/sim/numeric/dyadic.odin',
               'tools/check_notify_reaction_active/main.odin','tools/penalty_oracle/notify_reaction_active.c',
               'tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_active_player_relocations.inc',
               'tools/penalty_oracle/run_notify_reaction_active.py','tools/penalty_oracle/run_notify_reaction_batch.py',
               'tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/run_notify_message.py',
               'tools/penalty_oracle/main.c','tools/penalty_oracle/run.py',
               'research/functions/notify-message-static.json','research/functions/notify-relation-static.json',
               'research/functions/notify-player-resolver-static.json','research/functions/notify-active-player-static.json']
    report = dict(target_sha256=TARGET,cases=CASES,mismatches=0,completed_bounded_substeps=10,
                  repeat_identical=True,observer_matches_unobserved_original=True,
                  original_rng_crt_resolver_player_relation_helpers=True,original_rng_table_verified=True,
                  abi_x87_seh_and_buffers_preserved=True,max_draws=max_draws,refill_sites=sorted(refill_sites),
                  scenarios=[dict(number=j+1,name=name,counts=dict(groups[j])) for j,name in enumerate(NAMES)],
                  static_audit=static,mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),
                  sources_sha256={s:digest(ROOT/s) for s in sources},
                  limitations=['Present player/source61/club; player+35 low6bits=5 and AD9C6C=null.',
                               'Full player-update graph and diverted event00419840 remain open.',
                               'Source/manager/extra records distinct; player==source61 alias explicit.',
                               'Forced route1, no nation, dispatcher capture only; no queue/expiry integration.',
                               'Explicit CRT seed; no clock-dependent initial seeding or live equivalence.'])
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    (ROOT/'research/experiments/notify-reaction-active-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink()
    print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'},indent=2))


if __name__ == '__main__':
    main()
