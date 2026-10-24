#!/usr/bin/env python3
"""J1-J50: original41994E..4199FB club/roster/negative-relation fragment."""
import ast,json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
PREFIX,ROW,CASES=204012,4540,12800
TOPOLOGIES=['no_club','empty_roster','self_only_roster','one_player_each_position','eight_identity_cycle','repeated_single_player','alternating_two_players','mixed_null_self_other','mixed_with_refill','shared_relation_blocks_with_refill']
PATTERNS=['empty','positive_source_slot','negative_source_slot','full_other_targets','mixed_identity_slots']

def audit():
    pe=(ROOT/'game/cm0102.exe').read_bytes();assert digest(ROOT/'game/cm0102.exe')==TARGET
    blocks={};rel=set()
    for start,end in [(0x41994e,0x4199fb),(0x547af0,0x547bcb),(0x600a50,0x600c88),(0x53b900,0x53b99f),(0x5409b0,0x540a4c)]:
        out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={start:#x}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
        items=[]
        for line in out.splitlines():
            m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.*)',line)
            if not m:continue
            a=int(m[1],16);raw=bytes.fromhex(m[2]);assert read_va(pe,a,len(raw))==raw
            items.append(dict(address=a,bytes=raw.hex(),instruction=m[3]))
            if m[3].startswith(('call','j')):continue
            for token in re.findall(r'0x([0-9a-f]+)',m[3]):
                v=int(token,16)
                if 0x400000<=v<0xe00000:
                    off=raw.find(v.to_bytes(4,'little'))
                    if off>=0:rel.add((a+off,v))
        blocks[f'{start:08x}']=dict(end=end,items=items)
    inventory={(int(a,16),int(v,16)) for a,v in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle/club_notify_relocations.inc').read_text())}
    assert rel<=inventory,(rel-inventory)
    assert read_va(pe,0x4199fb,3)==bytes.fromhex('8b1653')
    d=dict(target_sha256=TARGET,functions=blocks,checked_absolute_operands=sorted(rel),checkpoint='4199FB: private RET before original date continuation')
    (ROOT/'research/functions/parent-event-club-static.json').write_text(json.dumps(d,indent=2)+'\n')
    return {k:len(v['items']) for k,v in blocks.items()}

def main():
    instructions=audit()
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_club.c','-o','build/parent_event_club_oracle.exe'])
    paths=[ROOT/'build'/f'parent-event-club-{s}.bin' for s in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_club_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==PREFIX+ROW*CASES and raw==paths[1].read_bytes()
    assert raw[12:PREFIX]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_parent_event_club','-o:none','-out:build/check_parent_event_club'])
    checker=ROOT/'build/check_parent_event_club';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in range(50)];bounds=set();sites=Counter();refills=set();replacement=set();maxdraw=maxcall=0
    for k in range(CASES):
        b=raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW];v=struct.unpack_from('<12I',b);o=struct.unpack_from('<6I',b,4516);c=groups[k//256];assert v[0]==k and v[1]==k//256
        c['cases']+=1;c['draws']+=o[0];c['relation_calls']+=o[1];c['policy_calls']+=o[2];c[f'policy_result_{o[3]}']+=1;c['changed_blocks']+=sum(b[296+j*24:320+j*24]!=b[488+j*24:512+j*24] for j in range(8));maxdraw=max(maxdraw,o[0]);maxcall=max(maxcall,o[1])
        assert o[2]==v[2]
        for j in range(o[0]):
            site,bound,value,before,after=struct.unpack_from('<IiiII',b,680+j*20);sites[site]+=1;bounds.add(bound)
            if before==50999 and after==0:refills.add(site);c['refills']+=1
            if bound==0:assert value==0 and before==after;c['zero_bound_calls']+=1
            if site==0x547b9a:replacement.add(value)
        if not v[2]:assert o[0]==o[1]==0 and b[296:488]==b[488:680]
    assert replacement=={0,1,2} and {-128,-64,-2,-1,0,1,2,3,5,12,64,127}<=bounds
    assert set(sites)=={0x4199ae,0x4199bf,0x547b9a} and refills==set(sites)
    # One mutation per serialized output field, including every trace/call slot;
    # sampled output classes at a fixture in each of the fifty domains.
    fields=list(range(488,680,4))+list(range(680,3880,4))+list(range(3880,4516,4))+list(range(4516,4540,4))+[44]
    tests=[((j%50)*256+(j*13)%256,off) for j,off in enumerate(fields)]
    tests += [(g*256+255,off) for g in range(50) for off in [488,680,684,3880,4516,4528,44]]
    bad=ROOT/'build/parent-event-club-mutated.bin';bad.write_bytes(raw)
    with bad.open('r+b',buffering=0) as f:
        for k,off in tests:
            at=PREFIX+k*ROW+off;f.seek(at);f.write(bytes([raw[at]^1]))
            try:
                p=subprocess.run([str(checker),str(bad),str(k)],capture_output=True,text=True);assert p.returncode==3,(k,off,p.stdout,p.stderr)
            finally:f.seek(at);f.write(raw[at:at+1])
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/parent_event_club.odin','src/sim/random/stream.odin','tools/check_parent_event_club/main.odin','tools/penalty_oracle/parent_event_club.c','tools/penalty_oracle/run_parent_event_club.py','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/parent-event-club-static.json']
    for path in ['tools/penalty_oracle/run_parent_event_club.py']:ast.parse((ROOT/path).read_text())
    report=dict(target_sha256=TARGET,cases=CASES,mismatches=0,completed_bounded_substeps=50,repeat_identical=True,checker_output=output,instruction_audit=instructions,real_547AF0_600A50_and_RNG_CRT=True,observed_unobserved_relation_blocks_RNG_identical=True,stack_x87_CW_TOP_SEH_and_input_guards_preserved=True,max_draws=maxdraw,max_relation_calls=maxcall,draw_sites={f'{s:08x}':n for s,n in sites.items()},refill_sites=[f'{s:08x}' for s in sorted(refills)],bounds=sorted(bounds),replacement_choices=sorted(replacement),mutations_detected=len(tests),counts={key:sum(c[key] for c in groups) for key in ['cases','draws','relation_calls','policy_calls','changed_blocks','refills','zero_bound_calls']},scenarios=[dict(number=g+1,topology=TOPOLOGIES[g//5],relations=PATTERNS[g%5],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},limitations=['Only original41994E..4199FB fragment executed via register/stack adapter and private RET checkpoint.','No complete419840 ABI or combined numeric-prefix/club proof; dates/list/419AD0 remain open.','Club ID0, globals count32/partitions8,32; canonical manager0/source1/manager2, manager IDs15/16. Policy arguments(club,1,1,0,0).','No parent-club traversal, arbitrary overlapping memory, outer dispatcher/expiry/live/full-match proof.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/parent-event-club-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
