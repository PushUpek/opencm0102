#!/usr/bin/env python3
"""Complete00866F60, internal score/exit observations, guarded real caller."""
import json,re,subprocess,struct
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_notify_reaction_active import audit_player
from run_notify_reaction_batch import audit_lookup

NAMES=['entry_self_or_zero_flags','signed_wrapping_score','morale_and_aux_thresholds',
       'seven_flag_groups_and_count_penalties','source59_player4e_guard',
       'score25_score18_flag_groups','flag4_source_attributes','grouped_flags_player40',
       'unconditional_flags_final_morale','continuous_remove_update_veto_cleanup']


def audit_veto():
    j=json.loads((ROOT/'research/functions/player-update-veto-static.json').read_text())
    pe=(ROOT/'game/cm0102.exe').read_bytes()
    assert j['target_sha256']==TARGET==digest(ROOT/'game/cm0102.exe')
    out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel',
        '--insn-width=16','--start-address=0x866f60','--stop-address=0x86723d',
        str(ROOT/'game/cm0102.exe')],text=True)
    decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines()
             if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
    assert decoded=={i['address']:i['bytes'] for i in j['items']}
    rel=set()
    for i in j['items']:
        raw=bytes.fromhex(i['bytes']);assert raw==read_va(pe,int(i['address'],16),len(raw))
        assert not i['instruction'].startswith('call')
        if i['instruction'].startswith('j'):continue
        for t in re.findall(r'0x([0-9a-f]+)',i['instruction']):
            a=int(t,16)
            if 0x400000<=a<0xe00000:
                off=raw.find(a.to_bytes(4,'little'))
                if off>=0:rel.add((int(i['address'],16)+off,a))
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/player_veto_relocations.inc').read_text()
    return dict(instructions=len(decoded),callees=[],relocations=len(rel),independent_decoder_and_pe_bytes=True)


def main():
    audits=dict(veto=audit_veto(),caller=audit_player(),lookup=audit_lookup())
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/player_update_veto.c','-o','build/player_update_veto_oracle.exe'])
    paths=[ROOT/'build'/f'player-update-veto-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
         'build/player_update_veto_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+20480*128
    run([ODIN,'build','tools/check_player_update_veto','-o:none','-out:build/check_player_update_veto'])
    checker=ROOT/'build/check_player_update_veto';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];exits=Counter();scores=set();counts=set();auxwords=set();selected=set();representatives={}
    for k in range(20480):
        b=raw[12+k*128:12+(k+1)*128];v=struct.unpack_from('<20I',b);o=struct.unpack_from('<12I',b,80)
        group=v[1];c=groups[group];c['cases']+=1;c['vetoes']+=o[0];c['saw_score']+=o[1];c[f'exit_{o[4]}']+=1;exits[o[4]]+=1
        assert group==k//2048 and o[0]==int(o[4]!=0)
        if o[1]:scores.add(o[2]);counts.add(o[3])
        if group==2 and v[10]:auxwords.add(v[11])
        if group==9:
            assert o[5]==1 and o[7]==1 and o[6]==(v[12]&~v[17])
            c['first_schedule_pair_only']+=v[18]==v[17] and v[19]==v[17] and o[9]==0xffffffff and o[11]==v[19]
        else:assert o[5]==o[7]==0
        for key in [(group,'exit',o[4]),(group,'count',o[3])]:
            if key not in representatives:representatives[key]=k;selected.add(k)
    assert all(c['cases']==2048 for c in groups)
    assert set(exits)==set(range(12)) and counts==set(range(8)) and len(scores)>=240
    assert auxwords=={0,5750,5751,7250,7251,32767,32768,65535}
    assert groups[0]['saw_score']==0 and groups[0]['vetoes']==0
    assert all(groups[5][f'exit_{e}'] for e in [2,3,4])
    assert groups[6]['exit_5'] and groups[7]['exit_6'] and groups[7]['exit_7']
    assert all(groups[8][f'exit_{e}'] for e in [8,9,10,11])
    assert 0<groups[9]['vetoes']<2048 and groups[9]['first_schedule_pair_only']
    tests=[(k,80+j*4) for k in sorted(selected) for j in range(12)]
    bad=ROOT/'build/player-update-veto-mutated.bin'
    for k,off in tests:
        mutated=bytearray(raw);mutated[12+k*128+off]^=1;bad.write_bytes(mutated)
        p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert p.returncode==3,(k,off,p.stdout,p.stderr)
    sources=['src/sim/records/player_update_veto.odin','tools/check_player_update_veto/main.odin',
             'tools/penalty_oracle/player_update_veto.c','tools/penalty_oracle/player_veto_relocations.inc',
             'tools/penalty_oracle/notify_active_player_relocations.inc','tools/penalty_oracle/run_player_update_veto.py',
             'tools/penalty_oracle/run_notify_reaction_active.py','tools/penalty_oracle/run_notify_reaction_batch.py',
             'tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/run_notify_message.py',
             'tools/penalty_oracle/run.py','tools/penalty_oracle/main.c',
             'research/functions/player-update-veto-static.json','research/functions/notify-active-player-static.json',
             'research/functions/notify-player-resolver-static.json']
    report=dict(target_sha256=TARGET,cases=20480,mismatches=0,completed_bounded_substeps=10,
                continuous_caller_cases=2048,repeat_identical=True,observed_final_state_matches_unobserved_original=True,
                native_internal_score_count_exit_compared=True,exit_counts=dict(exits),score_values=len(scores),flag_counts=sorted(counts),
                abi_x87_seh_buffers_preserved=True,rng_calls=0,audits=audits,
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),
                sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Canonical present source/player/club and nonnegative source IDs.',
                             'Continuous caller uses non-type5, player4E bit8 set, player49=0, player4F highbits70.',
                             'Helper may veto; helper=false reaches the subsequent4F guard and returns.',
                             'Full updater past all guards, event00419840, reaction/queue/expiry/live composition remain open.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/player-update-veto-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'},indent=2))


if __name__=='__main__':main()
