#!/usr/bin/env python3
"""F1--F10: real004D9460→7861E0→785D40→786010, existing active rings."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_player_update_event import audit_event
from run_notify_queue import audit as audit_queue
from run_notify_reaction_club import read_va

NAMES=['formatting_disabled_control','global_word_low_byte','global_word_high_byte_only',
       'manager_flag_one_word_zero','manager_flag_highbits_word_zero','distinct_secondary_club',
       'secondary_club_aliases_primary','duplicate_skips_enabled_postprocessing',
       'ring_wrap_with_postprocessing','full_updater_postprocessing_before_recursive_tail']

def audit_post():
    data=json.loads((ROOT/'research/functions/notify-queue-post-static.json').read_text())
    pe=(ROOT/'game/cm0102.exe').read_bytes();rel=set();counts={}
    for block in data['blocks']:
        out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',
            f"--start-address={block['start']:#x}",f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
        decoded={int(m[1],16):m[2].replace(' ','') for line in out.splitlines()
                 if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert decoded=={i['address']:i['bytes'] for i in block['items']};counts[hex(block['start'])]=len(decoded)
        for i in block['items']:
            raw=bytes.fromhex(i['bytes']);assert raw==read_va(pe,i['address'],len(raw))
            ins=i['instruction']
            if ins.startswith(('call','j')):continue
            for t in re.findall(r'0x([0-9a-f]+)',ins):
                target=int(t,16);off=raw.find(target.to_bytes(4,'little'))
                if 0x400000<=target<0xe00000 and off>=0:rel.add((i['address']+off,target))
    assert read_va(pe,0x7833d0,7)==bytes.fromhex('ff249dd4407800')
    rel.add((0x7833d3,0x7840d4)) # Absolute indirect-jump operand; branch not reached for BC0.
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/notify_queue_post_relocations.inc').read_text()
    return dict(instructions=counts,relocations=len(rel),independent_decoder_and_PE_bytes=True)

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    audits=dict(event=audit_event(),queue=audit_queue(),post=audit_post())
    pe=(ROOT/'game/cm0102.exe').read_bytes()
    for block in json.loads((ROOT/'research/functions/notify-queue-static.json').read_text())['blocks']:
        for item in block['items']:
            raw=bytes.fromhex(item['bytes']);assert read_va(pe,item['address'],len(raw))==raw
    audits['queue']['independent_PE_bytes_checked']=True
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/player_event_post.c','-o','build/player_event_post_oracle.exe'])
    paths=[ROOT/'build'/f'player-event-post-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
        'build/player_event_post_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==12+10240*1329 and raw==paths[1].read_bytes()
    run([ODIN,'build','tools/check_player_event_post','-o:none','-out:build/check_player_event_post'])
    checker=ROOT/'build/check_player_event_post';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];bases=set();positions=set()
    for k in range(10240):
        b=raw[12+k*1329:12+(k+1)*1329];v=struct.unpack_from('<32I',b);o=struct.unpack_from('<13I',b,512);q=struct.unpack_from('<8I',b,1233)
        g=v[1];assert g==k//1024;c=groups[g];c['cases']+=1;c['events']+=o[0];c['recursive_updates']+=o[2]
        copied=q[0]!=v[30]+v[20];c['copies']+=copied;c['duplicates']+=not copied
        c['counter_wraps']+=v[28]==0xffffffff and q[2]==0;c['ring_wraps']+=v[20]==99 and q[0]==v[30]
        assert q[2]==(v[28]+1)&0xffffffff and q[6]==q[2] and q[7]==0
        assert b[132]==0 and b[128+222]==0
        cfg=struct.unpack_from('<4I',b,1265);post=struct.unpack_from('<12I',b,1281)
        c['post_calls']+=post[0];c['renderer_calls']+=post[1];c['policy_true']+=post[6]+post[7]
        assert post[0]==post[1]==post[2] and post[8]==post[9]==0
        if g==0:assert post[0]==0 and post[3]==0xa5
        if g==2:assert cfg[0]==0 and cfg[1]==0x100
        if g in [3,4]:assert cfg[0]!=0 and cfg[1]==0
        if g in [5,6]:assert copied and post[0]==2 and post[5]==(2 if g==5 else 1)
        if g==7:assert not copied and post[0]==0 and post[3]==0xa5
        if g==8:assert q[0]==v[30] and post[0]==2
        if g==9:assert o[2]==o[3]==7
        bases.add(v[30]);positions.add(v[20])
    assert bases=={0,100,200} and positions==set(range(100))
    # Every output byte: source event, player/mapping, call statistics, actual ring slot, metadata.
    offsets=list(range(128,564))+list(range(1010,1265))+list(range(1281,1329))
    bad=ROOT/'build/player-event-post-mutated.bin'
    for j,off in enumerate(offsets):
        k=(j%10)*1024+(j%256);mutated=bytearray(raw);mutated[12+k*1329+off]^=1;bad.write_bytes(mutated)
        p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert p.returncode==3,(k,off,p.stdout,p.stderr)
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/player_event_post.odin','src/sim/records/player_event_queue.odin','src/sim/records/player_update_event.odin',
             'src/sim/records/player_record_gate.odin','src/sim/records/notify_queue.odin','src/sim/records/recovery_refresh.odin',
             'tools/check_player_event_post/main.odin','tools/penalty_oracle/player_event_post.c',
             'tools/penalty_oracle/run_player_event_post.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py',
             'tools/penalty_oracle/run_player_update_event.py','tools/penalty_oracle/run_notify_queue.py',
             'tools/penalty_oracle/player_update_event_relocations.inc','tools/penalty_oracle/player_record_gate_relocations.inc',
             'tools/penalty_oracle/player_veto_relocations.inc','tools/penalty_oracle/notify_active_player_relocations.inc',
             'tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_gate_relocations.inc',
             'research/functions/player-update-event-static.json','research/functions/notify-queue-static.json',
             'research/functions/notify-queue-post-static.json','tools/penalty_oracle/notify_queue_post_relocations.inc',
             'tools/penalty_oracle/club_notify_relocations.inc']
    counts={key:sum(c[key] for c in groups) for key in ['copies','duplicates','counter_wraps','ring_wraps','recursive_updates','post_calls','renderer_calls','policy_true']}
    report=dict(target_sha256=TARGET,cases=10240,mismatches=0,completed_bounded_substeps=10,
                repeat_identical=True,observed_and_unobserved_ring_player_and_metadata_identical=True,
                real_event_constructor_classification_dispatch_writer_copy=True,counts=counts,
                real_postprocessor_renderer_and_club_policy=True,renderer_BC0_returns_zero=True,downstream_419840_and_formatter_fatal_if_entered=True,native_full_updater_cases=1024,all_other_299_slots_and_15_partitions_preserved=True,
                ABI_x87_SEH_preserved=True,rng_calls=0,partition_bases=sorted(bases),positions=len(positions),
                audits=audits,mutations_detected=len(offsets),checker_output=output,
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Valid non-null input records; existing100-slot partitions in300-slot allocation; receiver IDs0..7/count16.',
                             'BC0 renderer returns0 with null callback; only scratch byte0 changes. Nonempty templates/00419840 paths are not reached.',
                             'Eight actual human-manager rows; flag reader and word enable postprocessing; club policy compares actual club ID to threshold0..15. No allocation, wider source overlaps or reaction/expiry integration.',
                             'Production updater composition begins at8672F8; native E10 starts full867240. No full guard-prefix production port.',
                             'Original file privately mapped; no live game or full-match equivalence.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/player-event-post-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['audits','sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
