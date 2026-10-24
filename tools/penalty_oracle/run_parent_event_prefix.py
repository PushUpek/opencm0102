#!/usr/bin/env python3
"""Fifty419840 guard/numeric-prefix domains with three x87 precisions."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
PREFIX,ROW,CASES=204012,218,38400
WORDS=[0,1,-1,2,-2,3,-3,99,-99,100,-100,5750,5751,7249,7250,7251,9000,9850,10000,-5750,-7250,-10000,-32768,32767,32766,-32767,16384,-16384,255,-255]
NAMES=['null_source','null_auxiliary','id_equals_count','id_above_count','already_handled_bit','already_handled_all_bits','zero_initial_flag','other_even_flag_bits']+[f'three_signed_words_{v}' for v in WORDS]+['refill_at_first_draw','refill_at_second_draw','refill_at_third_draw','zero_bias','maximum_bias','wrapping_CRT_refill','auxiliary_aliases_source','repeat_is_idempotent','repeat_with_auxiliary_alias','preserve_high_flag_bit','all_source_flag_rows','mixed_signed_word_sweep']
assert len(NAMES)==50

def audit():
    d=json.loads((ROOT/'research/functions/parent-event-prefix-static.json').read_text());assert d['target_sha256']==TARGET
    pe=(ROOT/'game/cm0102.exe').read_bytes();rel=set();counts={}
    for start,block in d['functions'].items():
        out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
        decoded={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
        assert decoded=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(decoded)
        for i in block['items']:
            raw=bytes.fromhex(i['bytes']);assert read_va(pe,i['address'],len(raw))==raw
            if i['instruction'].startswith(('call','j')):continue
            for token in re.findall(r'0x([0-9a-f]+)',i['instruction']):
                a=int(token,16);off=raw.find(a.to_bytes(4,'little'))
                if 0x400000<=a<0xe00000 and off>=0:rel.add((i['address']+off,a))
    assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel))==(ROOT/'tools/penalty_oracle/parent_event_prefix_relocations.inc').read_text()
    assert read_va(pe,0x41994e,5)==bytes.fromhex('8b463985c0')
    assert struct.unpack('<Q',read_va(pe,0x967890,8))[0]==0x3ff0000000000000
    assert struct.unpack('<Q',read_va(pe,0x967898,8))[0]==0x3f847ae147ae147b
    return dict(instructions=counts,relocations=len(rel),independent_decoder_PE_and_constants=True,checkpoint='0041994E → original00419AB9 epilogue',full_helper_executed=False)

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET;a= audit()
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_prefix.c','-o','build/parent_event_prefix_oracle.exe'])
    paths=[ROOT/'build'/f'parent-event-prefix-{suffix}.bin' for suffix in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_prefix_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert len(raw)==PREFIX+CASES*ROW and raw==paths[1].read_bytes()
    assert raw[12:PREFIX]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    run([ODIN,'build','tools/check_parent_event_prefix','-o:none','-out:build/check_parent_event_prefix']);checker=ROOT/'build/check_parent_event_prefix'
    output,_=run([str(checker),str(paths[0])]);groups=[Counter() for _ in NAMES];draw_values=[set() for _ in range(3)];refills=set();integer_diff=extended_diff=0
    for k in range(CASES):
        b=raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW];v=struct.unpack_from('<16I',b);o=struct.unpack_from('<6I',b,194);g=v[1]
        assert g==k//768;c=groups[g];c['cases']+=1;c[f'precision_{[24,53,64][v[2]]}']+=1;c['updates']+=o[1]==3;c['draws']+=o[0];c['repeated_calls']+=v[11]==2
        assert o[0]==o[1] and o[0] in [0,3]
        if g<=5:assert o[0]==0 and b[64:70]==b[70:76] and struct.unpack_from('<I',b,76)[0]==v[7]
        else:assert o[0]==3 and struct.unpack_from('<I',b,76)[0]==v[7]|1
        for j in range(o[0]):
            site,bound,value,before,after=struct.unpack_from('<IiiII',b,80+j*20);assert bound==41 and 0<=value<=40;draw_values[j].add(value)
            if before==50999 and after==0:refills.add(site);c['refills']+=1
        if k%3==0:
            triple=[raw[PREFIX+(k+j)*ROW:PREFIX+(k+j+1)*ROW] for j in range(3)]
            assert len({t[12:70] for t in triple})==1
            integer_diff+=len({t[70:76] for t in triple})>1;extended_diff+=len({t[140:170] for t in triple})>1
    assert all(s==set(range(41)) for s in draw_values) and refills=={0x4198b1,0x4198e6,0x41991b}
    assert integer_diff>0 and extended_diff>0
    offsets=list(range(70,218));tests=[((j%50)*768+(j%256)*3+(j%3),off) for j,off in enumerate(offsets)]
    tests += [(g*768+255*3+pc,off) for g in range(50) for pc in range(3) for off in [70,76,80,140,170,194,202]]
    bad=ROOT/'build/parent-event-prefix-mutated.bin';bad.write_bytes(raw)
    with bad.open('r+b',buffering=0) as fixture:
        for k,off in tests:
            at=PREFIX+k*ROW+off;fixture.seek(at);fixture.write(bytes([raw[at]^1]))
            try:
                p=subprocess.run([str(checker),str(bad),str(k)],capture_output=True,text=True);assert p.returncode==3,(k,off,p.stdout,p.stderr)
            finally:fixture.seek(at);fixture.write(raw[at:at+1])
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/parent_event_prefix.odin','src/sim/numeric/parent_event_decay.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_parent_event_prefix/main.odin','tools/penalty_oracle/parent_event_prefix.c','tools/penalty_oracle/parent_event_prefix_relocations.inc','tools/penalty_oracle/run_parent_event_prefix.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/parent-event-prefix-static.json']
    totals={key:sum(c[key] for c in groups) for key in ['cases','updates','draws','repeated_calls']}
    report=dict(target_sha256=TARGET,cases=CASES,mismatches=0,logical_fixtures=12800,precisions=[24,53,64],completed_bounded_substeps=50,repeat_identical=True,exact_pre_ftol_f80_and_full_ftol_results_compared=True,real_RNG_CRT_and_ftol=True,observed_unobserved_source_aux_flags_RNG_identical=True,ABI_x87_CW_TOP_SEH_and_guards_preserved=True,full_419840_helper_ported=False,counts=totals,integer_precision_differences=integer_diff,extended_precision_differences=extended_diff,refill_sites=sorted(refills),mutations_detected=len(tests),checker_output=output,audit=a,scenarios=[dict(number=j+1,name=name,counts=dict(groups[j])) for j,name in enumerate(NAMES)],corpus_sha256=digest(paths[0]),sources_sha256={s:digest(ROOT/s) for s in sources},limitations=['Prefix00419840..0041994E only; private JMP returns via original00419AB9 epilogue.','Club relations/policy, date/list allocation,00419AD0 and complete parent-reaction continuation remain open.','Canonical nonnegative source IDs0..7, valid source61 records or source61==source alias; no arbitrary overlapping words.','Nearest-even x87 PC24/53/64, masked exceptions; real ftol truncates and restores CW.','No outer-message dispatch/expiry composition or live/full-match equivalence.'])
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'research/experiments/parent-event-prefix-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios']},indent=2))
if __name__=='__main__':main()
