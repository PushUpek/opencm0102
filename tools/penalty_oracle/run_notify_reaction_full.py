#!/usr/bin/env python3
"""Fifty reaction81→full updater domains, intermediate snapshots and actual nested BC0 queue."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import audit_relations,read_va
from run_notify_reaction_active import audit_player
from run_notify_reaction_batch import audit_lookup
from run_player_update_event import audit_event
from run_player_record_gate import audit_gate
from run_player_update_veto import audit_veto
from run_notify_queue import audit as audit_queue

PREFIX,ROW,CASES=204012,3301,12800
FAMILIES=['eligible_full_updater','type5_early_exit','player4E_early_exit','player49_early_exit','player4F_guard','record_gate_hit']
MASKS=['none','20000','20','20020','40','20040','60','20060']
NAMES=[f'{family}_flags_{mask}' for family in FAMILIES for mask in MASKS]+['active_nested_queue_and_rng_refill','active_nested_queue_player_equals_aux']
assert len(NAMES)==50

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    audits=dict(relations=audit_relations(),player=audit_player(),lookup=audit_lookup(),event=audit_event(),gate=audit_gate(),veto=audit_veto(),queue=audit_queue())
    audits['player'].pop('reached_player_update_domain',None)
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_reaction_full.c','-o','build/notify_reaction_full_oracle.exe'])
    paths=[ROOT/'build'/f'notify-reaction-full-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
        'build/notify_reaction_full_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==PREFIX+CASES*ROW and raw==paths[1].read_bytes()
    assert raw[12:PREFIX]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_notify_reaction_full','-o:none','-out:build/check_notify_reaction_full'])
    checker=ROOT/'build/check_notify_reaction_full';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];choices=set();refills=set();event_positions=set();max_draws=0
    for k in range(CASES):
        b=raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW];v=struct.unpack_from('<12I',b);g=struct.unpack_from('<I',b,1594)[0]
        assert g==k//256;active=struct.unpack_from('<10I',b,1614);after=struct.unpack_from('<8I',b,1654)
        state=struct.unpack_from('<12I',b,2342);q=struct.unpack_from('<4I',b,3285);n=struct.unpack_from('<I',b,64)[0]
        c=groups[g];c['cases']+=1;c['draws']+=n;c['method_calls']+=q[3]
        events=state[3]+state[7]+state[11];c['nested_events']+=events
        copied=q[0]!=struct.unpack_from('<I',b,1694)[0];c['actual_queue_writes']+=copied
        max_draws=max(max_draws,n);assert events<=1 and q[3]<=3
        for j in range(3):
            if state[j*4+3]:event_positions.add(j);c[f'event_at_method_{j}']+=1
        if g<48:
            family,bits=divmod(g,8);assert active[0]==sum(mask for j,mask in enumerate([0x20000,0x20,0x40]) if bits&(1<<j))
            assert not copied
            if family in [1,2,3,4,5]:assert events==0
            if bits==0:assert q[3]==0
        else:
            assert struct.unpack_from('<i',b,1606)[0]==16
            assert copied==bool(events)
        if g==49:assert after[3]==after[4]
        for j in range(n):
            site,bound,result,before,last=struct.unpack_from('<IiiII',b,72+j*20)
            if site==0x631216:choices.add(result)
            if before==50999 and last==0:refills.add(site);c['refills']+=1
    assert choices==set(range(4)) and event_positions=={0,1,2}
    assert groups[48]['actual_queue_writes'] and groups[49]['actual_queue_writes'] and refills
    # Full positive comparison above; mutation checks select exactly the changed
    # fixture but execute the same comparisons. This avoids quadratic replay cost.
    offsets=list(range(48,1494))+list(range(1546,1594))+list(range(1602,1606))+list(range(1654,1686))+list(range(1782,3301))
    tests=[((j%50)*256+(j%256),off) for j,off in enumerate(offsets)]
    tests += [(g*256+255,off) for g in range(50) for off in [52,64,433,1654,2342,3285]]
    bad=ROOT/'build/notify-reaction-full-mutated.bin'
    bad.write_bytes(raw)
    with bad.open('r+b',buffering=0) as fixture:
        for k,off in tests:
            at=PREFIX+k*ROW+off;fixture.seek(at);fixture.write(bytes([raw[at]^1]))
            try:
                p=subprocess.run([str(checker),str(bad),str(k)],capture_output=True,text=True)
                assert p.returncode==3,(k,off,p.stdout,p.stderr)
            finally:
                fixture.seek(at);fixture.write(raw[at:at+1])
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/notify_reaction_full.odin','src/sim/records/notify_reaction_active.odin',
             'src/sim/records/player_update_full.odin','src/sim/records/player_update_event.odin','src/sim/records/player_event_post.odin',
             'src/sim/records/player_event_queue.odin','src/sim/records/player_update_veto.odin','src/sim/records/player_record_gate.odin',
             'src/sim/records/notify_queue.odin','src/sim/records/notify_message.odin','tools/check_notify_reaction_full/main.odin',
             'tools/penalty_oracle/notify_reaction_full.c','tools/penalty_oracle/run_notify_reaction_full.py','tools/penalty_oracle/main.c',
             'tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_active_player_relocations.inc',
             'tools/penalty_oracle/player_update_event_relocations.inc','tools/penalty_oracle/player_record_gate_relocations.inc',
             'tools/penalty_oracle/player_veto_relocations.inc','tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_gate_relocations.inc',
             'research/functions/notify-active-player-static.json','research/functions/player-update-event-static.json']
    totals={key:sum(c[key] for c in groups) for key in ['cases','draws','method_calls','nested_events','actual_queue_writes']}
    report=dict(target_sha256=TARGET,cases=CASES,mismatches=0,completed_bounded_substeps=50,repeat_identical=True,
                production_reaction81_uses_full_player_update=True,actual_nested_BC0_dispatcher_and_queue=True,
                outer_reaction_notification_dispatch_is_capture_boundary=True,
                intermediate_method_players_mapping_gate_cache_events_compared=True,
                observed_unobserved_full_player_ring_rng_relations_message_cache_identical=True,
                ABI_x87_SEH_and_neighbor_guards_preserved=True,counts=totals,max_draws=max_draws,
                refill_sites=sorted(refills),attribute_choices=sorted(choices),event_method_positions=sorted(event_positions),
                mutations_detected=len(tests),mutation_checker_selects_changed_fixture=True,checker_output=output,audits=audits,
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Six updater guard/gate families times eight reaction-mask subsets, plus refill/active-queue and auxiliary alias domains.',
                             'Canonical source/player IDs0..7 and stable lookup mapping; separate source/manager; optional player==source61.',
                             'GlobalAD9C6C=null: parent00419840 event-context path not covered.',
                             'Count32/managerID0 stale for primary48 domains; count16/managerID0 active and existing100-slot ring for final2 domains.',
                             'Actual nestedBC0 queue writes; final outer reaction message only prepared/captured, not dispatched into another queue.',
                             'No allocation/new partitions, complete expiry/outer-reaction delivery chain, broader overlaps or live/full-match evidence.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/notify-reaction-full-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['audits','sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
