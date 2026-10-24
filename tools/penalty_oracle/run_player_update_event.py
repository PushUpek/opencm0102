#!/usr/bin/env python3
"""D1--D10: real event construction and continuous update tail after record miss."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_player_update_veto import audit_veto
from run_notify_reaction_batch import audit_lookup

NAMES=['event_constructor_date_and_zero_slots','club_and_source_parameters',
       'three_name_values_and_aliases','prior_flags_parameter',
       'signed_player3f_parameter','dispatcher_without_handler',
       'dispatcher_stale_handler_near_boundary','continuous_update_flag40_absent',
       'continuous_update_wrong_record_type','recursive_flag_cleanup_order']

def audit_event():
    data=json.loads((ROOT/'research/functions/player-update-event-static.json').read_text())
    pe=(ROOT/'game/cm0102.exe').read_bytes();assert digest(ROOT/'game/cm0102.exe')==TARGET==data['target_sha256']
    rel=set();counts={};calls=[]
    for start,block in data['functions'].items():
        out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',
            f'--start-address=0x{start}',f"--stop-address=0x{block['end']}",str(ROOT/'game/cm0102.exe')],text=True)
        decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines()
                 if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert decoded=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(decoded)
        for i in block['items']:
            raw=bytes.fromhex(i['bytes']);assert raw==read_va(pe,int(i['address'],16),len(raw))
            ins=i['instruction']
            if ins.startswith('call'):calls.append(dict(site=i['address'],target=ins.split()[1]))
            if ins.startswith(('call','j')):continue
            for t in re.findall(r'0x([0-9a-f]+)',ins):
                a=int(t,16)
                if 0x400000<=a<0xe00000:
                    off=raw.find(a.to_bytes(4,'little'))
                    if off>=0:rel.add((int(i['address'],16)+off,a))
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/player_update_event_relocations.inc').read_text()
    assert len([c for c in calls if c['target']=='0x785790'])==7
    assert len([c for c in calls if c['target']=='0x867240'])==7
    assert len([c for c in calls if c['target']=='0x549d60'])==7
    return dict(instructions=counts,total_instructions=sum(counts.values()),callees=calls,relocations=len(rel),independent_decoder_and_pe_bytes=True)

def main():
    audits=dict(event=audit_event(),veto=audit_veto(),lookup=audit_lookup())
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/player_update_event.c','-o','build/player_update_event_oracle.exe'])
    paths=[ROOT/'build'/f'player-update-event-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
        'build/player_update_event_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==12+10240*564 and raw==paths[1].read_bytes()
    run([ODIN,'build','tools/check_player_update_event','-o:none','-out:build/check_player_update_event'])
    checker=ROOT/'build/check_player_update_event';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];signed_values=set();stale_gaps=set();name_aliases=set()
    for k in range(10240):
        b=raw[12+k*564:12+(k+1)*564];v=struct.unpack_from('<32I',b);o=struct.unpack_from('<13I',b,512)
        g=v[1];assert g==k//1024;c=groups[g];c['cases']+=1;c['events']+=o[0];c['parameter_writes']+=o[1];c['recursive_updates']+=o[2];c['cleanup_calls']+=o[3]
        assert o[0]==1 and o[1]==7
        assert b[128:132]==struct.pack('<I',0xbc0) and b[128+0xde]==0 and b[128+0xdf]==0
        assert o[5]==v[13]
        if g==4:signed_values.add(v[8]);c['parameter7_true']+=struct.unpack_from('<I',b,128+5+7*4)[0]
        if g==2:name_aliases.add(v[27])
        if g==6:stale_gaps.add(v[25]-16-v[2])
        if g==7:assert o[4]==0x29 and o[2]==0
        if g==8:assert o[4]==0x29 and o[2]==0
        if g==9:
            assert o[2]==o[3]==7 and list(o[6:])==[0x10,1,4,8,0x100,0x80,0x10000]
            assert struct.unpack_from('<I',b,352+0x45)[0]==0
    assert signed_values==set(range(256)) and stale_gaps=={1,2,3,4} and name_aliases=={0,1,2}
    # Every observed event/player/mapping/statistic byte has an independently rejected mutation.
    tests=[((off-128)%10*1024+(off%256),off) for off in range(128,564)]
    bad=ROOT/'build/player-update-event-mutated.bin'
    for k,off in tests:
        mutated=bytearray(raw);mutated[12+k*564+off]^=1;bad.write_bytes(mutated)
        p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert p.returncode==3,(k,off,p.stdout,p.stderr)
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/player_update_event.odin','src/sim/records/player_record_gate.odin',
             'tools/check_player_update_event/main.odin','tools/penalty_oracle/player_update_event.c',
             'tools/penalty_oracle/player_update_event_relocations.inc','tools/penalty_oracle/run_player_update_event.py',
             'research/functions/player-update-event-static.json','tools/penalty_oracle/main.c',
             'tools/penalty_oracle/player_record_gate_relocations.inc','tools/penalty_oracle/player_veto_relocations.inc',
             'tools/penalty_oracle/notify_active_player_relocations.inc','tools/penalty_oracle/run.py',
             'tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/run_player_update_veto.py',
             'tools/penalty_oracle/run_notify_reaction_batch.py']
    report=dict(target_sha256=TARGET,cases=10240,mismatches=0,completed_bounded_substeps=10,repeat_identical=True,
                observed_final_state_matches_unobserved_original=True,real_event_constructor_parameter_setter_dispatch=True,
                continuous_update_cases=3072,recursive_updates=7168,parameter_writes=71680,rng_calls=0,
                abi_x87_seh_buffers_preserved=True,audits=audits,
                signed_player3f_values=len(signed_values),stale_handler_distances=sorted(stale_gaps),
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),
                sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Only valid non-null player/source/club/name inputs; error logging paths are forbidden.',
                             'Dispatcher handler absent or stale; current handler785D40, downstream00419840 and delivery not covered.',
                             'Continuous original updater enters at867240; Odin composes real gate/event and tail from8672F8, not the entire guard prefix.',
                             'Nonzero flags use clubCF==source to pass original veto; recursion terminates at cleared4E.bit8.',
                             'Separate source/player/club/aux records; names may alias, wider partial overlaps untested.',
                             'No reaction/queue/expiry integration or live/full-match equivalence.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/player-update-event-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','audits']},indent=2))
if __name__=='__main__':main()
