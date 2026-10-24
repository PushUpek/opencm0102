#!/usr/bin/env python3
"""Original club-present reactions77..80, including real relation helpers."""
import json, re, struct, subprocess
from collections import Counter, defaultdict
from run import ROOT, TARGET, CC, WINE, ODIN, digest, run
from run_notify_message import audit

PREFIX, ROW, CASES = 204012, 1354, 7680


def read_va(pe, address, size):
    nt = struct.unpack_from('<I', pe, 60)[0]
    sh = nt+24+struct.unpack_from('<H', pe, nt+20)[0]
    for j in range(struct.unpack_from('<H', pe, nt+6)[0]):
        va, length, offset = struct.unpack_from('<III', pe, sh+j*40+12)
        if va <= address-0x400000 and address-0x400000+size <= va+length:
            start = offset+address-0x400000-va
            return pe[start:start+size]
    raise AssertionError(hex(address))


def audit_relations():
    parent = audit()
    data = json.loads((ROOT/'research/functions/notify-relation-static.json').read_text())
    pe = (ROOT/'game/cm0102.exe').read_bytes()
    assert digest(ROOT/'game/cm0102.exe') == TARGET == data['target_sha256']
    count, calls = 0, []
    for start, block in data['functions'].items():
        output = subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump',
            '-d', '-Mintel', '--insn-width=16', f'--start-address=0x{start}',
            f"--stop-address=0x{block['end']}", str(ROOT/'game/cm0102.exe')], text=True)
        decoded = {f'{int(m[1],16):08x}':m[2].replace(' ','') for line in output.splitlines()
                   if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert decoded == {i['address']:i['bytes'] for i in block['items']}
        for i in block['items']:
            raw = bytes.fromhex(i['bytes'])
            assert raw == read_va(pe, int(i['address'],16), len(raw))
            if i['instruction'].startswith('call'):
                assert i['instruction'].endswith('0x90cfc0')
                calls.append(i['address'])
        count += len(decoded)
    assert calls == ['00547ab2','00547b9a']
    return dict(helper_instructions=count, independent_decoder_and_pe_bytes=True,
                helper_rng_sites=calls, parent_instructions=parent['instructions']['00630ee0'])


def main():
    static = audit_relations()
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function',
         '-Wno-misleading-indentation','-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/notify_reaction_club.c','-o','build/notify_reaction_club_oracle.exe'])
    paths = [ROOT/'build'/f'notify-reaction-club-{s}.bin' for s in ['original','repeat']]
    win = lambda p:'Z:'+str(p).replace('/','\\')
    for path in paths:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
             'build/notify_reaction_club_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
    raw = paths[0].read_bytes()
    assert len(raw) == PREFIX+CASES*ROW and raw == paths[1].read_bytes()
    assert raw[12:PREFIX] == read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_notify_reaction_club','-o:none','-out:build/check_notify_reaction_club'])
    checker = ROOT/'build/check_notify_reaction_club'
    output,_ = run([str(checker),str(paths[0])])
    counts, nested, selected, representatives = Counter(), defaultdict(set), set(), {}
    helper_traces = Counter()
    for k in range(CASES):
        row = raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW]
        kind, ident = struct.unpack_from('<II',row,8)
        reaction,effect = struct.unpack_from('<ii',row,193)
        n, helpers = struct.unpack_from('<II',row,64)
        profile = struct.unpack_from('<I',row,1254)[0]
        counts[f'kind_{kind}'] += 1
        counts[f'effect_{effect}'] += 1
        counts['draws'] += n
        counts['source_relations_changed'] += row[1258:1282] != row[1306:1330]
        helper_traces[f'{helpers:x}'] += 1
        for key in [('profile',profile),('helpers',helpers)]:
            if key not in representatives:
                representatives[key] = k
                selected.add(k)
        for j in range(n):
            site,bound,result,before,after = struct.unpack_from('<IiiII',row,72+j*20)
            if bound == 0:
                assert result == 0 and before == after
                counts['zero_bound_no_advance'] += 1
                key = ('zero',0)
                if key not in representatives:
                    representatives[key] = k;selected.add(k)
            if site in [0x547ab2,0x547b9a]:
                nested[hex(site)].add(result)
                counts['nested_rng3'] += 1
                key = (site,result)
                if key not in representatives:
                    representatives[key] = k;selected.add(k)
    assert nested == {'0x547ab2':{0,1,2},'0x547b9a':{0,1,2}}
    assert set(helper_traces) == {'0','1','12','13','123','4','45','46','456'}
    assert counts['zero_bound_no_advance'] and counts['source_relations_changed']
    tests = []
    for k in sorted(selected):
        row = raw[PREFIX+k*ROW:]
        ident = struct.unpack_from('<I',row,12)[0]
        offsets = [48,52,56,60,64,68,193,197,374+ident*31+18,
                   374+ident*31+19,374+248+ident*79+12,374,1253]
        offsets += list(range(1306,1354,4))
        offsets += list(range(72,152,4))
        tests.extend((k,off) for off in offsets)
    tests.extend((0,152+j) for j in range(222))
    bad = ROOT/'build/notify-reaction-club-mutated.bin'
    for k, offset in tests:
        mutated = bytearray(raw);mutated[PREFIX+k*ROW+offset] ^= 1
        bad.write_bytes(mutated)
        result = subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert result.returncode == 3,(k,offset,result.stdout,result.stderr)
    sources = ['src/sim/records/notify_reaction_club.odin','src/sim/records/notify_reaction.odin',
               'src/sim/records/notify_message.odin','src/sim/random/stream.odin',
               'src/sim/random/traced.odin','src/sim/numeric/dyadic.odin',
               'tools/check_notify_reaction_club/main.odin','tools/penalty_oracle/notify_reaction_club.c',
               'tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/run_notify_reaction_club.py',
               'tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/main.c',
               'tools/penalty_oracle/run.py','research/functions/notify-message-static.json',
               'research/functions/notify-relation-static.json']
    report = dict(target_sha256=TARGET,cases=CASES,mismatches=0,repeat_identical=True,
                  observer_matches_unobserved_original=True,static_audit=static,
                  original_constructor_setters_rng_relation_helpers=True,
                  original_rng_table_verified=True,counts=dict(counts),helper_traces=dict(helper_traces),
                  nested_rng_results={s:sorted(v) for s,v in nested.items()},
                  mutations_detected=len(tests),checker_output=output,abi_x87_seh_guards=True,
                  corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},
                  limitations=['Club present, forced route1, no nation; dispatcher capture only.',
                               'Distinct source/manager and distinct relation records; no pointer aliases between objects.',
                               'RNG in-table only; no refill. Type81, queue/expiry integration and live remain open.'])
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    (ROOT/'research/experiments/notify-reaction-club-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink()
    print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'},indent=2))


if __name__ == '__main__':
    main()
