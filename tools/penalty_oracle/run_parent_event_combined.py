#!/usr/bin/env python3
"""K1-K50: one original419840 entry through numeric and club checkpoint."""
import ast,json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_parent_event_prefix import audit as audit_prefix
from run_parent_event_club import TOPOLOGIES,PATTERNS
PREFIX,ROW,CASES=204012,4642,9600

def audit():
    pe=(ROOT/'game/cm0102.exe').read_bytes();assert digest(ROOT/'game/cm0102.exe')==TARGET
    a=audit_prefix();a.pop('checkpoint');d=json.loads((ROOT/'research/functions/parent-event-club-static.json').read_text());assert d['target_sha256']==TARGET
    counts={}
    for start,block in d['functions'].items():
        decoded=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
        actual={int(m[1],16):m[2].replace(' ','') for line in decoded.splitlines() if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert actual=={i['address']:i['bytes'] for i in block['items']}
        for i in block['items']:assert read_va(pe,i['address'],len(bytes.fromhex(i['bytes'])))==bytes.fromhex(i['bytes'])
        counts[start]=len(actual)
    assert read_va(pe,0x4199fb,5)==bytes.fromhex('8b16538d44')
    return dict(prefix=a,club_instructions=counts,checkpoint='4199FB private JMP to original419AB9 epilogue; original41994E unpatched',full_419840_executed=False)

def main():
    a=audit()
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_combined.c','-o','build/parent_event_combined_oracle.exe'])
    paths=[ROOT/'build'/f'parent-event-combined-{suffix}.bin' for suffix in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_combined_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==PREFIX+CASES*ROW and raw==paths[1].read_bytes()
    assert raw[12:PREFIX]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_parent_event_combined','-o:none','-out:build/check_parent_event_combined'])
    checker=ROOT/'build/check_parent_event_combined';output,_=run([str(checker),str(paths[0])])
    groups=[Counter() for _ in range(50)];sites=Counter();refills=set();choices=set();bounds=set();integer_diff=extended_diff=0
    for k in range(CASES):
        b=raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW];v=struct.unpack_from('<12I',b);p=struct.unpack_from('<8I',b,4540);o=struct.unpack_from('<6I',b,4516);c=groups[k//192]
        assert v[0]==k and v[1]==k//192 and p[0]==k%3;c['cases']+=1;c[f'precision_{[24,53,64][p[0]]}']+=1;c['draws']+=o[0];c['relation_calls']+=o[1];c['policy_calls']+=o[2];c['updates']+=p[7]==3;c['repeated_calls']+=p[6]==2
        guard=(k//3)%64%16;active=guard>=6
        assert p[7]==3*active and o[2]==int(active and bool(v[2]))
        assert struct.unpack_from('<I',b,4638)[0]==(p[4]|1 if active else p[4])
        if not active:assert o[0]==o[1]==0 and b[296:488]==b[488:680] and b[4572:4578]==b[4578:4584]
        if active:assert [struct.unpack_from('<I',b,680+j*20)[0] for j in range(3)]==[0x4198b1,0x4198e6,0x41991b]
        for j in range(o[0]):
            site,bound,value,before,after=struct.unpack_from('<IiiII',b,680+j*20);sites[site]+=1;bounds.add(bound)
            if before==50999 and after==0:refills.add(site);c['refills']+=1
            if bound==0:assert before==after and value==0;c['zero_bound_calls']+=1
            if site==0x547b9a:choices.add(value)
        if k%3==0:
            triple=[raw[PREFIX+(k+j)*ROW:PREFIX+(k+j+1)*ROW] for j in range(3)]
            assert len({t[4:4540] for t in triple})==1 # integer club/RNG effects independent of precision
            integer_diff+=len({t[4578:4584] for t in triple})>1;extended_diff+=len({t[4584:4614] for t in triple})>1
    assert set(sites)=={0x4198b1,0x4198e6,0x41991b,0x4199ae,0x4199bf,0x547b9a}
    # All refill positions in the composed call are reported, not presumed to
    # be the same callsites as the separately seeded I/J corpora.
    assert refills and choices=={0,1,2} and integer_diff>0 and extended_diff>0
    fields=list(range(488,4540,4))+[44,4568]+list(range(4578,4642))
    tests=[((j%50)*192+(j%64)*3+(j%3),off) for j,off in enumerate(fields)]
    tests += [(g*192+63*3+pc,off) for g in range(50) for pc in range(3) for off in [488,680,3880,4516,4578,4584,4638]]
    bad=ROOT/'build/parent-event-combined-mutated.bin';bad.write_bytes(raw)
    with bad.open('r+b',buffering=0) as f:
        for k,off in tests:
            at=PREFIX+k*ROW+off;f.seek(at);f.write(bytes([raw[at]^1]))
            try:
                p=subprocess.run([str(checker),str(bad),str(k)],capture_output=True,text=True);assert p.returncode==3,(k,off,p.stdout,p.stderr)
            finally:f.seek(at);f.write(raw[at:at+1])
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/parent_event_combined.odin','src/sim/records/parent_event_prefix.odin','src/sim/records/parent_event_club.odin','src/sim/numeric/parent_event_decay.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_parent_event_combined/main.odin','tools/penalty_oracle/parent_event_combined.c','tools/penalty_oracle/run_parent_event_combined.py','tools/penalty_oracle/run_parent_event_prefix.py','tools/penalty_oracle/run_parent_event_club.py','tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/parent_event_prefix_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/parent-event-prefix-static.json','research/functions/parent-event-club-static.json']
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_combined.py').read_text())
    report=dict(target_sha256=TARGET,cases=CASES,logical_fixtures=3200,precisions=[24,53,64],mismatches=0,completed_bounded_substeps=50,repeat_identical=True,checker_output=output,real_original_entry_to_checkpoint=True,original_41994E_unpatched=True,full_helper_ported=False,real_relations_policy_RNG_CRT_ftol=True,exact_pre_ftol_f80_and_full_integer_results_compared=True,observed_unobserved_people_aux_flags_relations_RNG_identical=True,ABI_stack_x87_CW_TOP_SEH_and_guards_preserved=True,counts={key:sum(c[key] for c in groups) for key in ['cases','updates','draws','relation_calls','policy_calls','repeated_calls','refills','zero_bound_calls']},draw_sites={f'{s:08x}':n for s,n in sites.items()},refill_sites=[f'{s:08x}' for s in sorted(refills)],bounds=sorted(bounds),integer_precision_differences=integer_diff,extended_precision_differences=extended_diff,mutations_detected=len(tests),audit=a,scenarios=[dict(number=g+1,topology=TOPOLOGIES[g//5],relations=PATTERNS[g%5],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},limitations=['Original419840 through4199FB only; private JMP to original epilogue419AB9 before dates/list.','Each50 domain:64 logical cases x3 precisions, guards/source alias/repeated calls; not50 main stage5 milestones.','Canonical sourceID0, count32 except early count guards; clubID0, policy manager15/16, partitions8/32.','No other parent-policy partitions, date/list/419AD0, parent-reaction/outer-dispatch/expiry/live proof.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/parent-event-combined-result.json').write_text(json.dumps(report,indent=2)+'\n')
    paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
