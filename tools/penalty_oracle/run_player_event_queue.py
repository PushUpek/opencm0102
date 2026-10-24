#!/usr/bin/env python3
"""E1--E10: real004D9460→7861E0→785D40→786010, existing active rings."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_player_update_event import audit_event
from run_notify_queue import audit as audit_queue
from run_notify_reaction_club import read_va

NAMES=['active_receiver_equal_count_minus_16','real_BC0_classification_and_copy',
       'constructed_name_alias_values_delivered','sequence_counter_wrap',
       'previous_sequence_duplicate_suppresses_copy','overwrite_unread_destination',
       'overwrite_nonzero_destination_marker','ring_wrap_at_99','nonzero_partition_base',
       'continuous_updater_event_ring_and_recursive_cleanup']

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    audits=dict(event=audit_event(),queue=audit_queue())
    pe=(ROOT/'game/cm0102.exe').read_bytes()
    for block in json.loads((ROOT/'research/functions/notify-queue-static.json').read_text())['blocks']:
        for item in block['items']:
            raw=bytes.fromhex(item['bytes']);assert read_va(pe,item['address'],len(raw))==raw
    audits['queue']['independent_PE_bytes_checked']=True
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/player_event_queue.c','-o','build/player_event_queue_oracle.exe'])
    paths=[ROOT/'build'/f'player-event-queue-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
        'build/player_event_queue_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==12+10240*1265 and raw==paths[1].read_bytes()
    run([ODIN,'build','tools/check_player_event_queue','-o:none','-out:build/check_player_event_queue'])
    checker=ROOT/'build/check_player_event_queue';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];bases=set();positions=set()
    for k in range(10240):
        b=raw[12+k*1265:12+(k+1)*1265];v=struct.unpack_from('<32I',b);o=struct.unpack_from('<13I',b,512);q=struct.unpack_from('<8I',b,1233)
        g=v[1];assert g==k//1024;c=groups[g];c['cases']+=1;c['events']+=o[0];c['recursive_updates']+=o[2]
        copied=q[0]!=v[30]+v[20];c['copies']+=copied;c['duplicates']+=not copied
        c['counter_wraps']+=v[28]==0xffffffff and q[2]==0;c['ring_wraps']+=v[20]==99 and q[0]==v[30]
        assert q[2]==(v[28]+1)&0xffffffff and q[6]==q[2] and q[7]==0
        assert b[132]==0 and b[128+222]==0
        if g==0:assert v[2]==v[25]-16
        if g==4:assert not copied
        if g in [5,6]:assert copied
        if g==7:assert q[0]==v[30]
        if g==8:assert v[30] in [100,200]
        if g==9:assert o[2]==o[3]==7
        bases.add(v[30]);positions.add(v[20])
    assert bases=={0,100,200} and positions==set(range(100))
    # Every output byte: source event, player/mapping, call statistics, actual ring slot, metadata.
    offsets=list(range(128,564))+list(range(1010,1265))
    bad=ROOT/'build/player-event-queue-mutated.bin'
    for j,off in enumerate(offsets):
        k=(j%10)*1024+(j%256);mutated=bytearray(raw);mutated[12+k*1265+off]^=1;bad.write_bytes(mutated)
        p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert p.returncode==3,(k,off,p.stdout,p.stderr)
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/player_event_queue.odin','src/sim/records/player_update_event.odin',
             'src/sim/records/player_record_gate.odin','src/sim/records/notify_queue.odin','src/sim/records/recovery_refresh.odin',
             'tools/check_player_event_queue/main.odin','tools/penalty_oracle/player_event_queue.c',
             'tools/penalty_oracle/run_player_event_queue.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py',
             'tools/penalty_oracle/run_player_update_event.py','tools/penalty_oracle/run_notify_queue.py',
             'tools/penalty_oracle/player_update_event_relocations.inc','tools/penalty_oracle/player_record_gate_relocations.inc',
             'tools/penalty_oracle/player_veto_relocations.inc','tools/penalty_oracle/notify_active_player_relocations.inc',
             'tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_gate_relocations.inc',
             'research/functions/player-update-event-static.json','research/functions/notify-queue-static.json']
    counts={key:sum(c[key] for c in groups) for key in ['copies','duplicates','counter_wraps','ring_wraps','recursive_updates']}
    report=dict(target_sha256=TARGET,cases=10240,mismatches=0,completed_bounded_substeps=10,
                repeat_identical=True,observed_and_unobserved_ring_player_and_metadata_identical=True,
                real_event_constructor_classification_dispatch_writer_copy=True,counts=counts,
                native_full_updater_cases=1024,all_other_299_slots_and_15_partitions_preserved=True,
                ABI_x87_SEH_preserved=True,rng_calls=0,partition_bases=sorted(bases),positions=len(positions),
                audits=audits,mutations_detected=len(offsets),checker_output=output,
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Valid non-null input records; existing100-slot partitions in300-slot allocation; receiver IDs0..7/count16.',
                             'Actual manager flag reader returns0; formatting word0. Active formatting784100 and downstream00419840 remain open.',
                             'No allocation/new partitions, wider source/player overlaps or reaction/expiry integration.',
                             'Production updater composition begins at8672F8; native E10 starts full867240. No full guard-prefix production port.',
                             'Original file privately mapped; no live game or full-match equivalence.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/player-event-queue-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['audits','sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
