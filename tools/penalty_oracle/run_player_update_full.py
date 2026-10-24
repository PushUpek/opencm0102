#!/usr/bin/env python3
"""Fifty bounded full867240/8674E0 domains; real helper and queue composition."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_player_update_event import audit_event
from run_player_record_gate import audit_gate
from run_player_update_veto import audit_veto
from run_notify_reaction_active import audit_player
from run_notify_reaction_batch import audit_lookup
from run_notify_queue import audit as audit_queue
from run_player_event_post import audit_post

NAMES=[
 'lookup_count_equal','lookup_count_above','mapping_minus_one','mapping_minus_two','mapping_INT_MIN',
 'resolved_type_05','resolved_type_45','resolved_type_85','resolved_type_C5','different_resolved_player_type5',
 'missing_source61','club_id_mismatch','player4E_bit8_absent','player49_positive','player49_negative',
 'veto_flag1','veto_flag10','veto_flag100','veto_low_score_mask20','CF_identity_bypass_veto',
 'D3_identity_bypass_veto','player4F_70_guard','player4F_7F_guard','gate_bit40_absent_to_event',
 'gate_null_list_to_event','gate_empty_list_to_event','gate_wrong_id_or_kind_to_event','gate_hit_skips_event',
 'gate_hit_after_CF_bypass','gate_stale_cursor_reset_after_D3_bypass','wrapped_player44','signed_player3D_raise',
 'signed_player3D_preserved','unsigned_player3E_cleared','seven_recursive_removals','all_recursive_mask_subsets',
 'method_remove20','method_remove20000','method_remove40','method_remove_high_bit','method_absent_mask_still_updates',
 'method_first_schedule_pair','method_second_schedule_pair','method_duplicate_pairs_first_only','method_type5_exit_cleanup',
 'method_4E_exit_cleanup','method_veto_exit_cleanup','method_gate_hit_cleanup','method_active_postprocessing',
 'method_seven_recursive_calls_then_outer_cleanup']
assert len(NAMES)==50

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    audits=dict(event=audit_event(),gate=audit_gate(),veto=audit_veto(),player=audit_player(),lookup=audit_lookup(),queue=audit_queue(),post=audit_post())
    audits['player'].pop('reached_player_update_domain',None)
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/player_update_full.c','-o','build/player_update_full_oracle.exe'])
    paths=[ROOT/'build'/f'player-update-full-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
        'build/player_update_full_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==12+12800*1581 and raw==paths[1].read_bytes()
    run([ODIN,'build','tools/check_player_update_full','-o:none','-out:build/check_player_update_full'])
    checker=ROOT/'build/check_player_update_full';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];cache_tokens=set();subsets=set();positions=set()
    for k in range(12800):
        b=raw[12+k*1581:12+(k+1)*1581];v=struct.unpack_from('<32I',b);o=struct.unpack_from('<14I',b,512)
        q=struct.unpack_from('<8I',b,1237);post=struct.unpack_from('<12I',b,1285);ctrl=struct.unpack_from('<16I',b,1333);prefix=struct.unpack_from('<6I',b,1557)
        g=v[1];assert g==k//256;c=groups[g];c['cases']+=1;c['events']+=o[0];c['lookup_calls']+=prefix[0];c['veto_calls']+=prefix[1];c['veto_true']+=prefix[2];c['gate_calls']+=prefix[3];c['gate_hits']+=prefix[4]
        c['recursive_updates']+=o[2]-ctrl[1];c['cleanup_calls']+=o[3];c['post_calls']+=post[0]
        copied=q[0]!=v[30]+v[20];c['copies']+=copied;c['duplicates']+=o[0]!=0 and not copied
        cache_tokens.add(o[5]);positions.add(v[20])
        if g<=4:assert o[5]==0 and o[0]==0 and prefix[0]==1
        if 5<=g<=9:assert o[5]!=0 and prefix[1]==0 and o[0]==0
        if 10<=g<=14:assert prefix[1]==0 and o[0]==0
        if 15<=g<=18:assert prefix[1]==prefix[2]==1 and o[0]==0
        if 19<=g<=22:assert prefix[1]==1 and prefix[2]==0 and prefix[3]==0 and o[0]==0
        if 23<=g<=26:assert prefix[3]==1 and prefix[4]==0 and o[0]==1
        if 27<=g<=29:assert prefix[3]==prefix[4]==1 and o[0]==0
        if g==35:subsets.add(v[14])
        if g==40:assert v[14]==0 and o[0]==1 and o[3]==1
        if 44<=g<=47:assert o[0]==0 and o[3]==1 and o[6]==0x20
        if g==49:assert o[2]==o[3]==8 and list(o[6:])==[0x10,1,4,8,0x100,0x80,0x10000,0x20]
    assert cache_tokens==set(range(9)) and len(subsets)==128 and positions==set(range(100))
    # Mutation coverage of each observed output byte plus each domain's helper/counter observations.
    offsets=list(range(128,568))+list(range(1014,1269))+list(range(1285,1333))+list(range(1557,1581))
    tests=[((j%50)*256+(j%256),off) for j,off in enumerate(offsets)]
    tests += [(g*256,off) for g in range(50) for off in [512,520,524,532,1557,1561,1569]]
    bad=ROOT/'build/player-update-full-mutated.bin'
    for k,off in tests:
        mutated=bytearray(raw);mutated[12+k*1581+off]^=1;bad.write_bytes(mutated)
        p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert p.returncode==3,(k,off,p.stdout,p.stderr)
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/player_update_full.odin','src/sim/records/player_update_event.odin','src/sim/records/player_update_veto.odin',
             'src/sim/records/player_record_gate.odin','src/sim/records/player_event_queue.odin','src/sim/records/player_event_post.odin',
             'src/sim/records/notify_queue.odin','src/sim/records/recovery_refresh.odin','tools/check_player_update_full/main.odin',
             'tools/penalty_oracle/player_update_full.c','tools/penalty_oracle/run_player_update_full.py','tools/penalty_oracle/main.c',
             'tools/penalty_oracle/player_update_event_relocations.inc','tools/penalty_oracle/notify_queue_relocations.inc',
             'tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc',
             'tools/penalty_oracle/notify_queue_post_relocations.inc','tools/penalty_oracle/player_record_gate_relocations.inc',
             'tools/penalty_oracle/player_veto_relocations.inc','tools/penalty_oracle/notify_active_player_relocations.inc',
             'research/functions/player-update-event-static.json','research/functions/notify-active-player-static.json',
             'research/functions/player-update-veto-static.json','research/functions/player-record-gate-static.json',
             'research/functions/notify-queue-post-static.json','research/functions/notify-queue-static.json']
    totals={key:sum(c[key] for c in groups) for key in groups[0]}
    report=dict(target_sha256=TARGET,cases=12800,mismatches=0,completed_bounded_substeps=50,repeat_identical=True,
                full_production_guard_prefix=True,full_remove_method=True,full_reaction81_integration=False,
                observed_unobserved_ring_player_mapping_metadata_cache_text_identical=True,
                ABI_x87_SEH_and_neighbor_buffers_preserved=True,actual_helper_results_not_supplied_as_inputs=True,
                counts=totals,cache_tokens=sorted(cache_tokens),recursive_flag_subsets=len(subsets),
                mutations_detected=len(tests),checker_output=output,audits=audits,
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Eight source/player slots, four club rows; nonnegative source IDs; negative mapping results return null.',
                             'Source61 is a separate auxiliary record; no arbitrary partial source/player overlaps.',
                             'Real one-node/empty/null lookup lists; general acyclic list shapes retain separate C-series proof.',
                             'Existing100-slot rings within300 allocation; receiver IDs0..7,count16 when active; BC0 renderer returns0.',
                             'Recursive calls are reduced only after4E.bit8 cleared, where original lookup/cache runs and exits before veto.',
                             'No allocation/new partitions, complete reaction81 integration, continuous expiry chain or live/full-match evidence.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/player-update-full-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['audits','sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
