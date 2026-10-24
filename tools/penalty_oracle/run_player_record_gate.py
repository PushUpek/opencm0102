#!/usr/bin/env python3
"""Full gate/list lookup/iterator and guarded native caller: C1..C10."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_player_update_veto import audit_veto
from run_notify_reaction_active import audit_player
from run_notify_reaction_batch import audit_lookup

NAMES=['flag40_absent','null_list','empty_list','null_payload_stops_traversal',
       'wrong_ids_or_types','first_middle_last_match','first_duplicate_id_type2',
       'optional_output_and_club_stride','cursor_reset_and_other_bits','continuous_method_after_guard4f']


def audit_gate():
    data=json.loads((ROOT/'research/functions/player-record-gate-static.json').read_text())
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
    assert {x['target'] for x in calls}=={'0x4cca30','0x68d1b0'}
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/player_record_gate_relocations.inc').read_text()
    return dict(instructions=counts,callees=calls,relocations=len(rel),independent_decoder_and_pe_bytes=True)


def main():
    audits=dict(gate=audit_gate(),veto=audit_veto(),player=audit_player(),player_lookup=audit_lookup())
    audits["player"].pop("reached_player_update_domain",None)  # Static inventory, not the old type5 execution domain.
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000','tools/penalty_oracle/player_record_gate.c','-o','build/player_record_gate_oracle.exe'])
    paths=[ROOT/'build'/f'player-record-gate-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',
        'build/player_record_gate_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==12+10240*256 and raw==paths[1].read_bytes()
    run([ODIN,'build','tools/check_player_record_gate','-o:none','-out:build/check_player_record_gate'])
    checker=ROOT/'build/check_player_record_gate';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in NAMES];selected=set();representatives={};club_tokens=set()
    for k in range(10240):
        b=raw[12+k*256:12+(k+1)*256];v=struct.unpack_from('<10I',b);o=struct.unpack_from('<14I',b,200)
        g=v[1];assert g==k//1024;c=groups[g];c['cases']+=1;c['hits']+=o[0];c['lookup_calls']+=o[5];c['iterator_calls']+=o[6]
        c['flag40_cleared']+=(v[3]&0x40)!=0 and (o[2]&0x40)==0
        c['cursor_changed']+=o[1]!=v[6];c['output_written']+=o[3]!=0x12345678
        assert o[2]&~0x40==v[3]&~0x40
        if g==7 and v[7]:club_tokens.add(o[3])
        if g==9:
            assert o[0]==o[5]==o[7]==o[9]==1 and o[8]==0
            c['first_schedule_pair_only']+=o[11]==0xffffffff and k%3!=0 and o[13]==0x20
        if g==0:assert o[1]==v[6] and o[5]==o[6]==0
        if g==1:assert o[1]==v[6] and o[5]==1 and o[6]==0
        if g==2:assert o[1]==0 and o[6]==1
        if g==3:assert o[0]==0 and o[1]!=0
        for key in [(g,'hit',o[0]),(g,'matched',o[4]),(g,'iterator',o[6]),(g,'output',o[3])]:
            if key not in representatives:representatives[key]=k;selected.add(k)
    assert all(c['cases']==1024 for c in groups)
    assert all(groups[g]['hits']==0 for g in range(5))
    assert all(groups[g]['hits']==1024 for g in [5,6,7,9])
    assert 0<groups[8]['hits']<1024 and club_tokens=={1,2,3,4}
    assert groups[9]['first_schedule_pair_only']
    tests=[(k,200+j*4) for k in sorted(selected) for j in range(14)]
    bad=ROOT/'build/player-record-gate-mutated.bin'
    for k,off in tests:
        mutated=bytearray(raw);mutated[12+k*256+off]^=1;bad.write_bytes(mutated)
        p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True)
        assert p.returncode==3,(k,off,p.stdout,p.stderr)
    sources=['src/sim/records/player_record_gate.odin','tools/check_player_record_gate/main.odin',
             'tools/penalty_oracle/player_record_gate.c','tools/penalty_oracle/player_record_gate_relocations.inc',
             'tools/penalty_oracle/player_veto_relocations.inc','tools/penalty_oracle/notify_active_player_relocations.inc',
             'tools/penalty_oracle/run_player_record_gate.py','tools/penalty_oracle/run_player_update_veto.py',
             'tools/penalty_oracle/run_notify_reaction_active.py','tools/penalty_oracle/run_notify_reaction_batch.py',
             'tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/run_notify_message.py',
             'tools/penalty_oracle/run.py','tools/penalty_oracle/main.c',
             'research/functions/player-record-gate-static.json','research/functions/player-update-veto-static.json',
             'research/functions/notify-active-player-static.json','research/functions/notify-player-resolver-static.json']
    report=dict(target_sha256=TARGET,cases=10240,mismatches=0,completed_bounded_substeps=10,repeat_identical=True,
                observed_final_state_matches_unobserved_original=True,real_gate_lookup_iterator=True,
                native_continuous_method_cases=1024,caller_is_not_a_complete_production_method_port=True,
                abi_x87_seh_buffers_preserved=True,rng_calls=0,club_tokens=sorted(club_tokens),audits=audits,
                scenarios=[dict(number=j+1,name=n,counts=dict(groups[j])) for j,n in enumerate(NAMES)],
                mutations_detected=len(tests),checker_output=output,corpus_sha256=digest(paths[0]),
                sources_sha256={s:digest(ROOT/s) for s in sources},
                limitations=['Eight source/player slots, four club rows, at most eight acyclic list nodes/records.',
                             'Standalone gate and complete lookup/iterator ported; native caller checks only the defined guard domain.',
                             'Caller removes20 to zero flags, veto=false,4F highbits0, gate finds a type2 record and returns1.',
                             'Full updater past gate miss,004D9460,event00419840,reaction/queue/expiry/live integration remain open.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/player-record-gate-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'},indent=2))


if __name__=='__main__':main()
