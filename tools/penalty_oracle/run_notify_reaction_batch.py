#!/usr/bin/env python3
"""Ten bounded reaction substeps: aliases, RNG refill, real type81 fallback."""
import json, re, struct, subprocess
from collections import Counter
from run import ROOT, TARGET, CC, WINE, ODIN, digest, run
from run_notify_reaction_club import audit_relations, read_va

PREFIX, ROW, CASES = 204012, 1374, 10240
NAMES = ['shared_relation_record', 'source_equals_manager_positive',
         'source_equals_manager_negative_guard', 'initial_rng_refill',
         'outer_relation_rng_refill', 'nested_relation_rng_refill',
         'type81_source_id_count_rejection', 'type81_negative_mapping',
         'type81_resolved_without_source61', 'type81_resolved_without_club']


def audit_lookup():
    data = json.loads((ROOT/'research/functions/notify-player-resolver-static.json').read_text())
    pe = (ROOT/'game/cm0102.exe').read_bytes()
    assert data['target_sha256'] == TARGET == digest(ROOT/'game/cm0102.exe')
    out = subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump',
        '-d','-Mintel','--insn-width=16','--start-address=0x4cf5a0','--stop-address=0x4cf5e2',
        str(ROOT/'game/cm0102.exe')],text=True)
    decoded = {f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines()
               if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
    assert decoded == {i['address']:i['bytes'] for i in data['items']}
    for i in data['items']:
        raw = bytes.fromhex(i['bytes'])
        assert raw == read_va(pe,int(i['address'],16),len(raw))
        assert not i['instruction'].startswith('call')
    return dict(instructions=len(decoded),independent_decoder_and_pe_bytes=True,callees=[])


def main():
    relations, lookup = audit_relations(), audit_lookup()
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function',
         '-Wno-misleading-indentation','-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/notify_reaction_batch.c','-o','build/notify_reaction_batch_oracle.exe'])
    paths = [ROOT/'build'/f'notify-reaction-batch-{s}.bin' for s in ['original','repeat']]
    win = lambda p:'Z:'+str(p).replace('/','\\')
    for path in paths:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
             'build/notify_reaction_batch_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
    raw = paths[0].read_bytes()
    assert len(raw) == PREFIX+CASES*ROW and raw == paths[1].read_bytes()
    assert raw[12:PREFIX] == read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_notify_reaction_batch','-o:none','-out:build/check_notify_reaction_batch'])
    checker = ROOT/'build/check_notify_reaction_batch'
    output,_ = run([str(checker),str(paths[0])])
    groups, representatives, selected = [Counter() for _ in NAMES], {}, set()
    negative_indices, resolved_indices = set(), set()
    for k in range(CASES):
        row = raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW]
        scenario = struct.unpack_from('<I',row,1354)[0]
        assert scenario == k//1024
        c = groups[scenario]
        n, helpers = struct.unpack_from('<II',row,64)
        effect = struct.unpack_from('<i',row,197)[0]
        c['cases'] += 1;c['draws'] += n;c[f'helper_trace_{helpers:x}'] += 1
        c[f'effect_{effect}'] += 1
        c['source_relation_changes'] += row[1258:1282] != row[1306:1330]
        c['manager_relation_changes'] += row[1282:1306] != row[1330:1354]
        keys = [(scenario,'helper',helpers)]
        if scenario < 3:
            assert row[1258:1282] == row[1282:1306]
            assert row[1306:1330] == row[1330:1354]
        if scenario == 7:
            negative_indices.add(struct.unpack_from('<i',row,1370)[0])
        resolved = struct.unpack_from('<I',row,1362)[0]
        if scenario in [8,9]:
            assert resolved == struct.unpack_from('<i',row,1370)[0]
            resolved_indices.add(resolved)
        else:
            assert resolved == 0xffffffff
        if scenario >= 6:
            assert helpers == 0 and n == 1 and effect == 1
            assert row[1258:1306] == row[1306:1354]
        for j in range(n):
            site,bound,result,before,after = struct.unpack_from('<IiiII',row,72+j*20)
            if before == 50999 and after == 0:
                c[f'refill_{site:08x}'] += 1
                keys.append((scenario,'refill',site))
            if bound == 0:
                assert before == after and result == 0
                c['zero_bound_no_advance'] += 1
            if site in [0x547ab2,0x547b9a]:
                c['nested_rng3'] += 1
                keys.append((scenario,site,result))
        for key in keys:
            if key not in representatives:
                representatives[key] = k;selected.add(k)
    assert all(c['cases'] == 1024 for c in groups)
    assert groups[0]['manager_relation_changes'] > 0
    assert groups[1]['effect_1'] == 1024 and groups[1]['source_relation_changes'] > 0
    assert groups[2]['effect_-1'] == 1024 and groups[2]['nested_rng3'] == 0
    assert groups[2]['draws'] == 2048
    assert groups[3]['refill_0063101e'] == 1024
    assert groups[4]['refill_00631347'] == groups[4]['refill_006313e4'] == 512
    assert groups[5]['refill_00547ab2'] and groups[5]['refill_00547b9a']
    assert negative_indices == {-1,-2,-2147483648} and resolved_indices == set(range(8))
    tests = []
    for k in sorted(selected):
        row = raw[PREFIX+k*ROW:]
        ident = struct.unpack_from('<I',row,12)[0]
        offsets = [48,52,56,60,64,68,193,197,374+ident*31+18,
                   374+ident*31+19,374+248+ident*79+12,374,1253,1362]
        offsets += list(range(1306,1354,4)) + list(range(72,152,4))
        tests.extend((k,off) for off in offsets)
    tests.extend((0,152+j) for j in range(222))
    bad = ROOT/'build/notify-reaction-batch-mutated.bin'
    for k,offset in tests:
        modified = bytearray(raw);modified[PREFIX+k*ROW+offset] ^= 1
        bad.write_bytes(modified)
        result = subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert result.returncode == 3,(k,offset,result.stdout,result.stderr)
    sources = ['src/sim/records/notify_reaction_alias.odin','src/sim/records/notify_reaction_fallback.odin',
               'src/sim/records/notify_reaction_club.odin','src/sim/records/notify_reaction.odin',
               'src/sim/records/notify_message.odin','src/sim/random/stream.odin',
               'src/sim/random/traced.odin','src/sim/numeric/dyadic.odin',
               'tools/check_notify_reaction_batch/main.odin','tools/penalty_oracle/notify_reaction_batch.c',
               'tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/run_notify_reaction_batch.py',
               'tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/run_notify_message.py',
               'tools/penalty_oracle/main.c','tools/penalty_oracle/run.py',
               'research/functions/notify-message-static.json','research/functions/notify-relation-static.json',
               'research/functions/notify-player-resolver-static.json']
    report = dict(target_sha256=TARGET,cases=CASES,mismatches=0,completed_bounded_substeps=10,
                  repeat_identical=True,observer_matches_unobserved_original=True,
                  original_rng_crt_resolver_relation_helpers=True,original_rng_table_verified=True,
                  abi_x87_seh_and_buffers_preserved=True,
                  scenarios=[dict(number=j+1,name=name,counts=dict(groups[j])) for j,name in enumerate(NAMES)],
                  static_audit=dict(relations=relations,lookup=lookup),
                  mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),
                  sources_sha256={s:digest(ROOT/s) for s in sources},
                  limitations=['Forced route1, no nation, dispatcher capture only; no queue insertion.',
                               'Type81 fallback branches only; full player reaction remains open.',
                               'Exact same or distinct relation blocks; partial-overlap aliases are outside scope.',
                               'RNG refill uses explicit CRT state; clock-dependent initial seeding not tested.'])
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    (ROOT/'research/experiments/notify-reaction-batch-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink()
    print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'},indent=2))


if __name__ == '__main__':
    main()
