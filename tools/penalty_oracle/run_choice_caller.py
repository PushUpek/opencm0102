#!/usr/bin/env python3
"""Acquire and independently replay full original choice calls in the fixture domain."""
import argparse,json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def parse(raw):
    assert struct.unpack_from('<8I',raw)==(0x4c484343,3492,1048576,44,26,16,36,440)
    pos=32;cases=[]
    for k in range(3492):
        start=pos;row=struct.unpack_from('<24I',raw,pos);pos+=96
        assert row[0]==k and row[20] in (131072,1048576)
        arena=raw[pos:pos+row[20]];pos+=row[20]
        draws=[struct.unpack_from('<11I',raw,pos+j*44) for j in range(row[18])];pos+=row[18]*44
        nums=[raw[pos+j*26:pos+(j+1)*26] for j in range(row[19])];pos+=row[19]*26
        props=[struct.unpack_from('<IIii',raw,pos+j*16) for j in range(row[21])];pos+=row[21]*16
        external=[struct.unpack_from('<9I',raw,pos+j*36) for j in range(row[22])];pos+=row[22]*36
        initial=[struct.unpack_from('<IIIiiIIiiiiiiIIiiiIIiiiQI10Ii9IiIIiIi11IiIiiIIii9I4iIIiiiIII6iIII4i4Ii',raw,pos+j*440) for j in range(row[23])];pos+=row[23]*440
        cases.append(dict(offset=start,row=row,arena=arena,draws=draws,numeric=nums,proposals=props,external=external,initial=initial))
    assert pos==len(raw)
    return cases

def main():
    cli=argparse.ArgumentParser();cli.add_argument("--mutation-prefix",default="",help="Run only this mutation group; writes an explicitly incremental report")
    options=cli.parse_args()
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    run(['python3','tools/choice_audit/build_relocations.py'])
    exe=ROOT/'build/choice_caller_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/choice_caller.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/choice-caller-original.bin';repeat=ROOT/'build/choice-caller-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_choice_caller','-out:build/check_choice_caller']);checker=ROOT/'build/check_choice_caller';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(original),str(table)]);print(output)
    cases=parse(raw);draws=[d for c in cases for d in c['draws']];nums=[n for c in cases for n in c['numeric']]
    mutations={};bad=ROOT/'build/choice-caller-mutated.bin';first=cases[0];numeric_case=next(c for c in cases if c['numeric'])
    tests=[('final_rng',first['offset']+40),('no_winner_output',first['offset']+56),('RNG_result',first['offset']+96+131072+16),('RNG_before',first['offset']+96+131072+20),('RNG_site',first['offset']+96+131072),('RNG_depth',first['offset']+96+131072+4),('ftol_result',numeric_case['offset']+96+131072+numeric_case['row'][18]*44+18),('ftol_value',numeric_case['offset']+96+131072+numeric_case['row'][18]*44+15)]
    proposal_case=next(c for c in cases if c['proposals'] and c['proposals'][0][3]>c['proposals'][0][2]);proposal_offset=proposal_case['offset']+96+131072+proposal_case['row'][18]*44+proposal_case['row'][19]*26
    tests.extend([('proposal_old_score',proposal_offset+8),('proposal_candidate',proposal_offset),('proposal_outputs',proposal_offset+4)])
    external_case=next(c for c in cases[492:588] if c['external'] and any(e[6] for e in c['external']));external_offset=external_case['offset']+96+external_case['row'][20]+external_case['row'][18]*44+external_case['row'][19]*26+external_case['row'][21]*16
    tests.extend([('external_result',external_offset+20),('external_selector',external_offset+12),('external_mode',external_offset+16)])
    calendar_case=next(c for c in cases[492:588] if any(e[4]==1 and e[8] for e in c['external']) and struct.unpack_from('<i',c['arena'],0x18388)[0]>=400 and c['arena'][0x30000+0x9a06]==0)
    parent_case=next(c for c in cases[492:588] if any(e[4]==1 and e[5]==0 and e[6] for e in c['external']))
    tests.extend([('availability_input',calendar_case['offset']+96+0x30000+0x9a06),('parent_reference_input',parent_case['offset']+96+0x18400)])
    initial_case=next(c for c in cases if c['initial']);initial_offset=initial_case['offset']+96+initial_case['row'][20]+initial_case['row'][18]*44+initial_case['row'][19]*26+initial_case['row'][21]*16+initial_case['row'][22]*36
    tests.extend([('initial_distance',initial_offset+4),('initial_bound',initial_offset+12),('initial_quality',initial_offset+16),('goal_called',initial_offset+20),('goal_result',initial_offset+24),('goal_bound',initial_offset+28),('goal_quality',initial_offset+32),('manager_context',initial_offset+36),('manager_four',initial_offset+40),('manager_adjustment',initial_offset+44),('manager_quality',initial_offset+48)])
    goal_case=next(c for c in cases[588:] if c['initial'] and c['initial'][0][5]==1)
    subject=struct.unpack_from('<I',goal_case['arena'],0xf582)[0]-0x20000000
    subject_side=goal_case['arena'][subject+0x27];slot=struct.unpack_from('<b',goal_case['arena'],subject+0x19)[0]
    tests.append(('goal_subject_flag_input',goal_case['offset']+96+0xaa6d+subject_side*0x18e3+slot*8+4))
    branch_matrix={}
    for c in cases:
        subject=struct.unpack_from('<I',c['arena'],0xf582)[0]-0x20000000
        side=c['arena'][subject+0x27];slot=struct.unpack_from('<b',c['arena'],subject+0x19)[0]
        boosted=bool(struct.unpack_from('<Q',c['arena'],0xaa6d+side*0x18e3+slot*8)[0]&(1<<32))
        for e in c['initial']:
            key=f'goal_{e[6]}_boost_{int(boosted)}' if e[5] else 'half_skipped'
            branch_matrix[key]=branch_matrix.get(key,0)+1
    assert all(branch_matrix.get(f'goal_{v}_boost_{b}',0)>0 for v in range(3) for b in range(2)) and branch_matrix.get('half_skipped',0)>0
    context_case=next(c for c in cases if c['initial'] and struct.unpack_from('<I',c['arena'],0x10014)[0])
    tests.append(('manager_context_word_input',context_case['offset']+96+0x18569))
    manager_branches={str(q):0 for q in (1,2,3)}
    roster_mutation=False
    for c in cases:
        for initial_event in c['initial']:
            queries=[e for e in c['external'] if e[1]==initial_event[0]]
            manager_branches[str(len(queries))]+=1
            if len(queries)==3 and not roster_mutation:
                subject=struct.unpack_from('<I',c['arena'],0xf582)[0]-0x20000000;side=c['arena'][subject+0x27]
                roster=struct.unpack_from('<I',c['arena'],0x9032+side*208+0x23)[0]-0x20000000
                target=0 if queries[2][5]==0 else 0x20014000+(queries[2][5]-1)*110
                match=next((i for i in range(20) if struct.unpack_from('<I',c['arena'],roster+i*446+0x69)[0]==target),None)
                if match is not None:
                    tests.append(('manager_roster_activity_input',c['offset']+96+roster+match*446+0x19,128));roster_mutation=True
    assert all(manager_branches.values()) and roster_mutation
    identity_matrix={}
    for c in cases[660:756]:
        fixture=c['row'][0]//3;variant=(fixture-220)//4;different=((fixture-220)//2)%2;side=(fixture-220)%2
        assert len(c['initial'])==1
        e=c['initial'][0];assert e[0]==side*20+1
        expected_called=int(variant<6);expected_index=3 if variant in (1,2,4,5) else 0xffffffff
        assert e[13:15]==(expected_called,expected_index)
        subject=struct.unpack_from('<I',c['arena'],0xf582)[0]-0x20000000
        assert int(c['arena'][subject+0x27]!=c['arena'][0x4796+e[0]*446+0x27])==different
        queries=[q for q in c['external'] if q[1]==e[0]]
        if variant in (3,4,5):assert queries[2][5]==0
        key=f'variant_{variant}_different_side_{different}'
        identity_matrix[key]=identity_matrix.get(key,0)+1
        checkpoint_offset=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==220:
            tests.extend([('manager_roster_called',checkpoint_offset+52),('manager_roster_index',checkpoint_offset+56)])
        if fixture==228:
            tests.append(('manager_duplicate_first_identity_input',c['offset']+96+0x40000+3*446+0x69,struct.pack('<I',0x20015054)))
        if fixture==236:
            tests.append(('manager_null_first_identity_input',c['offset']+96+0x40000+3*446+0x69,struct.pack('<I',0x20015054)))
    assert len(identity_matrix)==16 and set(identity_matrix.values())=={6}

    position_matrix={};position_inputs={}
    for c in cases[756:900]:
        fixture=c['row'][0]//3;variant=(fixture-252)//4;end=((fixture-252)//2)%2
        assert len(c['initial'])==1
        e=c['initial'][0];assert e[18]==1
        expected=0 if end else (0,1000,500,-250,1000,500,1000,500,-250,0,0,1000)[variant]
        assert e[16]-e[10]==expected
        key=f'variant_{variant}_source_end_{end}';position_matrix[key]=position_matrix.get(key,0)+1
        at=0x4796+e[0]*446
        attrs=tuple(struct.unpack_from('<I',c['arena'],at+o)[0] for o in (0x99,0xe5,0xc1))
        values=tuple(n[8:26] for n in c['numeric'] if struct.unpack_from('<I',n)[0] in (0x6c7146,0x6c7157))
        assert len(values)==2
        position_inputs.setdefault(attrs,{})[c['row'][1]]=values
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==252:
            tests.extend((name,checkpoint+offset) for name,offset in [('position_context',60),('position_four',64),('position_adjustment',68),('position_box',72)])
        if fixture==256:tests.append(('position_source_flag_input',c['offset']+96+0xaa6d,16))
        if fixture==276:tests.append(('position_match_tactic_input',c['offset']+96+0x9766,8))
        if fixture==264:tests.append(('position_attribute_input',c['offset']+96+at+0x99))
    assert len(position_matrix)==24 and set(position_matrix.values())=={6}
    position_raw_sensitive=sum(len({tuple(v[:10] for v in values) for values in pcs.values()})>1 for pcs in position_inputs.values())
    position_integer_sensitive=sum(len({tuple(v[10:] for v in values) for values in pcs.values()})>1 for pcs in position_inputs.values())
    gate_matrix={};gate_branches={};gate_thresholds={}
    for c in cases:
        for e in c['initial']:
            sign='positive' if e[20]>0 else 'negative' if e[20]<0 else 'zero'
            key=f'{sign}_neighbor_{e[24]}' if e[19] else 'tactic_one_skipped'
            gate_branches[key]=gate_branches.get(key,0)+1
            if e[19]:gate_thresholds.setdefault(e[20],{})[c['row'][1]]=e[23]
    assert all(gate_branches.get(f'{sign}_neighbor_{called}',0)>0 for sign in ('positive','negative','zero') for called in (0,1)) and gate_branches.get('tactic_one_skipped',0)>0
    for c in cases[900:1044]:
        fixture=c['row'][0]//3;variant=(fixture-300)//4;one=((fixture-300)//2)%2
        assert len(c['initial'])==1;e=c['initial'][0];assert e[19]==1-one
        key=f'variant_{variant}_tactic_one_{one}';gate_matrix[key]=gate_matrix.get(key,0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==300:
            tests.extend((name,checkpoint+offset) for name,offset in [('gate_called',76),('gate_product',80),('gate_bound',84),('gate_saved_draw',88),('gate_threshold',92),('gate_neighbor_called',100)])
            tests.append(('gate_signed_attribute_input',c['offset']+96+0x4796+e[0]*446+0x104))
    assert len(gate_matrix)==24 and set(gate_matrix.values())=={6}
    neighbor_matrix={};neighbor_branches={}
    for c in cases:
        for e in c['initial']:
            moved=(e[33]>>16)&255
            key='not_called' if not e[24] else 'rejected' if not e[26] else 'moved' if moved else 'same_cell'
            neighbor_branches[key]=neighbor_branches.get(key,0)+1
    for c in cases[1044:1140]:
        fixture=c['row'][0]//3;variant=(fixture-348)//2;mode=(variant//2)%4
        assert len(c['initial'])==1;e=c['initial'][0];assert e[24]==1
        assert e[26]==int(mode!=2) and ((e[33]>>16)&255)==int(mode not in (2,3))
        if variant>=8 and mode not in (2,3):assert e[34]==0
        delta=e[35]-e[12]
        assert (delta!=0)==bool(variant%2 and mode not in (2,3))
        if delta:assert (delta<0)==(variant>=8)
        key=f'variant_{variant}';neighbor_matrix[key]=neighbor_matrix.get(key,0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==348:
            tests.extend((name,checkpoint+offset) for name,offset in [('neighbor_coordinate',106),('neighbor_result',108),('neighbor_rng_before',112),('neighbor_rng_after',124),('neighbor_target',136),('neighbor_distance',140),('neighbor_quality',144)])
        if fixture==360:
            tests.append(('neighbor_busy_input',c['offset']+96+0x4796+20*446+0x2b,2))
    assert len(neighbor_matrix)==16 and set(neighbor_matrix.values())=={6} and all(neighbor_branches.get(key,0)>0 for key in ('not_called','rejected','moved','same_cell'))
    lane_matrix={};lane_draw_patterns={}
    for c in cases:
        for e in c['initial']:
            sites=tuple(d[0] for d in c['draws'][e[39]:e[43]])
            key=','.join(f'{site:08X}' for site in sites) or 'none';lane_draw_patterns[key]=lane_draw_patterns.get(key,0)+1
    assert all(lane_draw_patterns.get(key,0)>0 for key in ('none','006C7474','006C74B8','006C7474,006C74B8'))
    for c in cases[1140:1332]:
        fixture=c['row'][0]//3;variant=(fixture-380)//2
        assert len(c['initial'])==1;e=c['initial'][0];lane_matrix[str(variant)]=lane_matrix.get(str(variant),0)+1
        if variant>=16:assert e[44]&255==252 and all(d[0]!=0x6c74b8 for d in c['draws'][e[39]:e[43]])
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==380:
            tests.extend((name,checkpoint+offset) for name,offset in [('lane_rng_before',148),('lane_draw_start',160),('lane_rng_after',164),('lane_draw_end',176),('lane_flags',180),('lane_quality',184),('lane_target_distance',188)])
        if fixture==388:tests.append(('lane_line_input',c['offset']+96+0x8eaf))
    assert len(lane_matrix)==32 and set(lane_matrix.values())=={6}
    density_matrix={};density_counts={};power_counts={}
    for c in cases:
        for e in c['initial']:
            density_counts[str(e[47])]=density_counts.get(str(e[47]),0)+1
            if e[49]:power_counts[str(e[47])]=power_counts.get(str(e[47]),0)+1
    for c in cases[1332:1476]:
        fixture=c['row'][0]//3;variant=(fixture-444)//2;pattern=variant if variant<16 else (variant-16)%4
        assert len(c['initial'])==1;e=c['initial'][0]
        count=(0,1,2,3,60,0,3,3,3,0,3,3,1,0,3,2)[pattern]
        power=int(variant<16 and count<3);bonus=(2700,800,100)[count] if power else 0
        assert e[47:51]==(count,e[45]+400*(5-count)+bonus,power,bonus)
        density_matrix[str(variant)]=density_matrix.get(str(variant),0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==444:
            tests.extend((name,checkpoint+offset) for name,offset in [('density_count',192),('density_quality',196),('density_power_called',200),('density_bonus',204)])
        if fixture==454:tests.append(('density_exact_tactic_input',c['offset']+96+0x16800+22,2))
        if fixture==468:tests.append(('density_diagonal_input',c['offset']+96+0x4796+20*446+0x102))
    assert len(density_matrix)==24 and set(density_matrix.values())=={6} and all(power_counts.get(str(c),0)>0 for c in (0,1,2))
    action_matrix={};action_values={};action_penalties={'called':0,'skipped':0}
    for c in cases:
        for e in c['initial']:
            value=e[53]&255;action_values[str(value)]=action_values.get(str(value),0)+1
            key='called' if e[61]>e[57] else 'skipped';action_penalties[key]+=1
    for c in cases[1476:1572]:
        fixture=c['row'][0]//3;variant=(fixture-492)//2
        assert len(c['initial'])==1;e=c['initial'][0]
        value=(2,0,1,0,1,0,128,255,0,1,2,2,2,0,1,0)[variant]
        raw_state=(2,0,1,2,2,2,128,255,128,255,2,2,2,2,0,1)[variant]
        assert e[53]&255==value and e[61]-e[57]==int(value!=raw_state)
        action_matrix[str(variant)]=action_matrix.get(str(variant),0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==492:
            tests.extend((name,checkpoint+offset) for name,offset in [('action_coords',208),('action_argument',212),('action_return',216),('action_short',217),('action_rng_before',220),('action_draw_start',232),('action_rng_after',236),('action_draw_end',248),('action_quality',252)])
        if fixture==494:tests.append(('action_aux_signed_input',c['offset']+96+0x17000+0x30))
        if fixture==498:tests.append(('action_bound_input',c['offset']+96+0x4796+0x2d))
    assert len(action_matrix)==16 and set(action_matrix.values())=={6} and all(action_penalties.values()) and all(str(v) in action_values for v in (0,1,2,128,255))
    selector_matrix={};selector_branches={};selector_precision={};selector_raw_precision={}
    for c in cases:
        for e in c['initial']:
            if not e[63]:key='skipped'
            elif (e[44]>>8)&255:key='attack_box'
            elif e[47]==0:key='no_opponents'
            else:key='one_or_two_opponents'
            selector_branches[key]=selector_branches.get(key,0)+1
    for c in cases[1572:1716]:
        fixture=c['row'][0]//3;variant=(fixture-524)//2;mode=variant%8
        assert len(c['initial'])==1;e=c['initial'][0];assert e[63]==int(mode in (0,1,2,3,6))
        selector_matrix[str(variant)]=selector_matrix.get(str(variant),0)+1
        selector_precision.setdefault(fixture,set()).add(e[64])
        numeric=[(j,n) for j,n in enumerate(c['numeric']) if struct.unpack_from('<I',n)[0]==0x6c77f6]
        selector_raw_precision.setdefault(fixture,set()).add(numeric[0][1][8:18] if numeric else b'')
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==524:
            tests.extend((name,checkpoint+offset) for name,offset in [('selector_called',256),('selector_bonus',260),('selector_quality',264)])
        if fixture==524 and c['row'][1]==64:
            numeric_start=c['offset']+96+c['row'][20]+c['row'][18]*44
            tests.extend([('selector_raw_value',numeric_start+numeric[0][0]*26+8),('selector_attribute_ad_input',c['offset']+96+0x4796+e[0]*446+0xad),('selector_selector_input',c['offset']+16)])
        if fixture==542 and c['row'][1]==64:tests.append(('selector_attribute9d_input',c['offset']+96+0x4796+e[0]*446+0x9d))
    assert len(selector_matrix)==24 and set(selector_matrix.values())=={6} and all(selector_branches.get(key,0)>0 for key in ('skipped','attack_box','no_opponents','one_or_two_opponents'))
    selector_integer_sensitive=sum(len(v)>1 for v in selector_precision.values());selector_raw_sensitive=sum(len(v)>1 for v in selector_raw_precision.values());assert selector_integer_sensitive>0 and selector_raw_sensitive>0
    pressure_matrix={};pressure_branches={str(k):0 for k in range(3)}
    for c in cases:
        for e in c['initial']:pressure_branches[str(e[66])]+=1
    for c in cases[1716:2004]:
        fixture=c['row'][0]//3;variant=(fixture-572)//2;mode=(variant//4)%4
        assert len(c['initial'])==1;e=c['initial'][0]
        assert e[66]==(1 if mode in (0,2) else 2)
        assert e[67]==(0x3e4ccccd,0x3f19999a,0x3f800000)[variant//16]
        if mode==2:assert (e[33]>>16)&255
        pressure_matrix[str(variant)]=pressure_matrix.get(str(variant),0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==572 and c['row'][1]==64:
            tests.extend((name,checkpoint+offset) for name,offset in [('pressure_branch',268),('pressure_coefficient',272),('pressure_four',276),('pressure_secondary',280)])
            j=next(j for j,n in enumerate(c['numeric']) if struct.unpack_from('<I',n)[0]==0x6c784e)
            tests.append(('pressure_raw_value',c['offset']+96+c['row'][20]+c['row'][18]*44+j*26+8))
            tests.append(('pressure_source106_input',c['offset']+96+0x4796+0x106))
        if fixture==580 and c['row'][1]==64:tests.append(('pressure_source10b_input',c['offset']+96+0x4796+0x10b))
        if fixture==586 and c['row'][1]==64:tests.append(('pressure_ad_input',c['offset']+96+0x4796+e[0]*446+0xad))
        if fixture==604 and c['row'][1]==64:tests.append(('pressure_class_id_input',c['offset']+96+0x18600))
    assert len(pressure_matrix)==48 and set(pressure_matrix.values())=={6} and all(pressure_branches.values())
    tactic_matrix={};tactic_branches={key:0 for key in ('skipped','rejected','own_end','scored')};tactic_zero=0
    for c in cases:
        for e in c['initial']:
            numeric=[n for n in c['numeric'] if struct.unpack_from('<II',n)==(0x6c7961,e[0])]
            key='skipped' if e[2]!=1 else 'rejected' if not e[78] else 'scored' if numeric else 'own_end'
            tactic_branches[key]+=1
    for c in cases[2004:2292]:
        fixture=c['row'][0]//3;variant=(fixture-668)//2;word=variant//12;position=(variant//4)%3;attribute=variant%4
        assert len(c['initial'])==1;e=c['initial'][0]
        roots=[(j,d) for j,d in enumerate(c['draws']) if d[0]==0x6c7909]
        assert bool(roots)==(word==0 and position==2)
        assert bool(e[78])==(word!=0 or position!=2 or attribute<2)
        numeric=[(j,n) for j,n in enumerate(c['numeric']) if struct.unpack_from('<II',n)==(0x6c7961,e[0])]
        assert bool(numeric)==(word==0 and position!=1 and bool(e[78]))
        if word==0 and position==2 and attribute<2:assert roots[0][1][4]==0;tactic_zero+=1
        tactic_matrix[str(variant)]=tactic_matrix.get(str(variant),0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==668 and c['row'][1]==64:
            tests.extend((name,checkpoint+offset) for name,offset in [('tactic_rng_before',284),('tactic_draw_start',296),('tactic_rng_after',300),('tactic_draw_end',312),('tactic_reached',316),('tactic_quality',320),('tactic_four',324),('tactic_secondary',328),('tactic_adjustment',332)])
            tests.extend([('tactic_raw_value',c['offset']+96+c['row'][20]+c['row'][18]*44+numeric[0][0]*26+8),('tactic_source106_input',c['offset']+96+0x4796+0x106),('tactic_source_position_input',c['offset']+96+0x4796+0x103,b'\x01')])
        if fixture==684 and c['row'][1]==64:tests.append(('tactic_guard_bound',c['offset']+96+c['row'][20]+roots[0][0]*44+12))
        if fixture==692 and c['row'][1]==64:tests.append(('tactic_exact_word_input',c['offset']+96+0x16800+2,2))
    assert len(tactic_matrix)==48 and set(tactic_matrix.values())=={6} and all(tactic_branches.values()) and tactic_zero==12
    box_matrix={};box_masks={str(mask):0 for mask in (0,2,3)}
    for c in cases:
        for e in c['initial']:
            if e[83]:box_masks[str(e[84])]+=1
    for c in cases[2292:2676]:
        fixture=c['row'][0]//3;variant=(fixture-764)//2;source_box=(variant//8)%2;target=(variant//4)%2
        assert len(c['initial'])==1;e=c['initial'][0]
        assert e[83]==1 and e[84]==(3 if source_box else 2) * target
        box_matrix[str(variant)]=box_matrix.get(str(variant),0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==792 and c['row'][1]==64:
            tests.extend((name,checkpoint+offset) for name,offset in [('box_reached',336),('box_mask',340),('box_square',344),('box_linear',348),('box_quality',352)])
            for j,n in enumerate(c['numeric']):
                site=struct.unpack_from('<I',n)[0]
                if site in (0x6c7a6f,0x6c7aa1):tests.append((f'box_raw_{site:08x}',c['offset']+96+c['row'][20]+c['row'][18]*44+j*26+8))
            tests.append(('box_source_argument_input',c['offset']+8,b'\x00\x00\x00\x00'))
        if fixture==822 and c['row'][1]==64:tests.append(('box_source_attribute_input',c['offset']+96+0x4796+0x106))
        if fixture==764 and c['row'][1]==64:tests.append(('box_source_tactic_input',c['offset']+96+0x16800))
    assert len(box_matrix)==64 and set(box_matrix.values())=={6} and all(box_masks.values())
    cross_matrix={};cross_masks={str(mask):0 for mask in (0,3,7)}
    for c in cases:
        for e in c['initial']:
            if e[88]:cross_masks[str(e[90])]+=1
    for c in cases[2676:2964]:
        fixture=c['row'][0]//3;variant=(fixture-892)//2;mode=variant%6;flag=variant//6
        assert len(c['initial'])==1;e=c['initial'][0];cross=mode in (0,2)
        assert e[88]==1 and e[89]==int(cross) and e[90]==(7 if flag in (1,6) else 3) * int(cross)
        cross_matrix[str(variant)]=cross_matrix.get(str(variant),0)+1
        checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36
        if fixture==904 and c['row'][1]==64:
            tests.extend((name,checkpoint+offset) for name,offset in [('cross_reached',356),('cross_called',360),('cross_mask',364),('cross_first',368),('cross_second',372),('cross_four',376),('cross_adjustment',380),('cross_context',384),('cross_quality',388)])
            for j,n in enumerate(c['numeric']):
                site=struct.unpack_from('<I',n)[0]
                if site in (0x6c7b15,0x6c7b30,0x6c7b67):tests.append((f'cross_raw_{site:08x}',c['offset']+96+c['row'][20]+c['row'][18]*44+j*26+8))
            tests.extend([('cross_source_flags_input',c['offset']+96+0xaa6d+4,4),('cross_candidate_ad_input',c['offset']+96+0x4796+e[0]*446+0xad,struct.pack('<I',0x459c3fff)),('cross_source8d_input',c['offset']+96+0x4796+0x8d),('cross_source_e1_input',c['offset']+96+0x4796+0xe1,struct.pack('<I',0xc59c3fff))])
    assert len(cross_matrix)==48 and set(cross_matrix.values())=={6} and all(cross_masks.values())
    route_masks={};route_reached=0
    for c in cases:
        for j,e in enumerate(c['initial']):
            assert e[97]==e[78]
            if not e[97]:continue
            route_reached+=1;route_masks[str(e[98])]=route_masks.get(str(e[98]),0)+1
            checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36+j*440
            if c['row'][1]==64 and not any(test[0]=='route_reached' for test in tests):
                tests.extend((name,checkpoint+offset) for name,offset in [('route_reached',392),('route_mask',396),('route_distance',400),('route_quality',404),('route_four',408),('route_adjustment',412),('route_secondary',416)])
        if c['row'][1]==64:
            for j,n in enumerate(c['numeric']):
                site=struct.unpack_from('<I',n)[0];name=f'route_raw_{site:08x}'
                if site in (0x6c7df5,0x6c7e64,0x6c7f61,0x6c7f86) and not any(test[0]==name for test in tests):tests.append((name,c['offset']+96+c['row'][20]+c['row'][18]*44+j*26+8))
    assert all(any(int(mask)&bit for mask in route_masks) for bit in (1,2,4,8))
    near_masks={};near_queries={};near_reached=0
    for c in cases:
        for j,e in enumerate(c['initial']):
            assert e[104]==e[78]
            if not e[104]:continue
            near_reached+=1;near_masks[str(e[105])]=near_masks.get(str(e[105]),0)+1;key=f'{e[106]}:{e[107]}';near_queries[key]=near_queries.get(key,0)+1
            checkpoint=c['offset']+96+c['row'][20]+c['row'][18]*44+c['row'][19]*26+c['row'][21]*16+c['row'][22]*36+j*440
            if c['row'][1]==64 and not any(test[0]=='near_reached' for test in tests):tests.extend((name,checkpoint+offset) for name,offset in [('near_reached',420),('near_mask',424),('near_queries',428),('near_results',432),('near_quality',436)])
        if c['row'][1]==64:
            for j,n in enumerate(c['numeric']):
                site=struct.unpack_from('<I',n)[0];name=f'near_raw_{site:08x}'
                if site in (0x6c802f,0x6c8069,0x6c810c,0x6c820a) and not any(test[0]==name for test in tests):tests.append((name,c['offset']+96+c['row'][20]+c['row'][18]*44+j*26+8))
        if c['row'][0]//3==822 and c['row'][1]==64:tests.append(('near_busy_input',c['offset']+96+0x4796+c['initial'][0][0]*446+0x2b,2))
    assert all(any(int(mask)&bit for mask in near_masks) for bit in (1,2,4,8))
    final_relations={};final_actions={};final_precision={}
    for c in cases[2964:3108]:
        fixture=c['row'][0]//3;variant=(fixture-988)//2;key=str(variant);final_relations[key]=final_relations.get(key,0)+1
        assert len(c['initial'])==1
        if variant%4==0:assert bool(c['proposals'])==((variant//4) not in (1,2,5))
        if fixture==1012 and c['row'][1]==64:tests.append(('final_positive_relation_input',c['offset']+96+0x18700+0x1c,struct.pack('<I',0x20014000+3*110)))
        if fixture==996 and c['row'][1]==64:tests.append(('final_negative_relation_input',c['offset']+96+0x18700+0x28,struct.pack('<I',0x20014000+3*110)))
    for c in cases[3108:]:
        fixture=c['row'][0]//3;variant=(fixture-1036)//2;final_actions[str(variant)]=final_actions.get(str(variant),0)+1
        final_precision.setdefault(fixture,set()).add(tuple((e[1],e[3]) for e in c['proposals']))
        if fixture==1104 and c['row'][1]==64:tests.append(('final_e9_input',c['offset']+96+0x4796+0xe9,struct.pack('<I',0x41200000)))
        if fixture==1124 and c['row'][1]==64:tests.append(('final_d9_input',c['offset']+96+0x4796+0xd9,struct.pack('<I',0x41700000)))
    assert len(final_relations)==24 and set(final_relations.values())=={6} and len(final_actions)==64 and set(final_actions.values())=={6}
    final_sensitive=sum(len(v)>1 for v in final_precision.values());assert final_sensitive>0
    available_attempts=len(tests);available_mutations=len({test[0] for test in tests})
    if options.mutation_prefix:tests=[t for t in tests if t[0].startswith(options.mutation_prefix)];assert tests
    bad.write_bytes(raw)
    for name,offset,*mask in tests:
        size=len(mask[0]) if mask and isinstance(mask[0],bytes) else 1
        original_bytes=raw[offset:offset+size]
        changed=mask[0] if mask and isinstance(mask[0],bytes) else bytes([raw[offset]^(mask[0] if mask else 1)])
        with bad.open('r+b') as f:f.seek(offset);f.write(changed)
        try:
            p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
        finally:
            with bad.open('r+b') as f:f.seek(offset);f.write(original_bytes)

    audit=json.loads((ROOT/'research/experiments/choice-caller-audit.json').read_text())
    sites=sorted({d[0] for d in draws});numeric_sites=sorted({struct.unpack_from('<I',n)[0] for n in nums});winners=sum(c['row'][13]!=0 for c in cases)
    assert winners>0 and winners<len(cases) and max(c['row'][18] for c in cases)>8 and any(d[1] for d in draws)
    uncovered_rng=sorted({c['site'].upper() for c in audit['calls'] if c['target']=='0090cfc0'}-{f'{a:08X}' for a in sites})
    uncovered_numeric=sorted({c['site'].upper() for c in audit['calls'] if c['target']=='00945640'}-{f'{a:08X}' for a in numeric_sites})
    proposal_events=sum(len(c['proposals']) for c in cases);ties=sum(p[2]==p[3] for c in cases for p in c['proposals']);updates=[sum(p[3]>p[2] for p in c['proposals']) for c in cases]
    assert not uncovered_rng and not uncovered_numeric and ties>0 and max(updates)>1
    external_events=[e for c in cases for e in c['external']];generated_events=[e for c in cases[492:588] for e in c['external']]
    helper_calls={name:sum(e[6+i] for e in generated_events) for i,name in enumerate(('parent','available05','available06'))}
    assert all(helper_calls.values()) and {e[4] for e in generated_events}=={0,1} and any(e[5]==0 for e in generated_events) and any(e[5]!=0 for e in generated_events)
    sources=['src/sim/geometry/choice_caller.odin','src/sim/geometry/choice_final.odin','src/sim/geometry/choice_action_select.odin','src/sim/numeric/choice_action_limits.odin','tools/check_choice_caller/full_replay.odin','src/sim/geometry/angle_gate.odin','src/sim/geometry/forward_guards.odin','src/sim/geometry/choice_near_adjust.odin','src/sim/numeric/choice_near_adjust.odin','src/sim/geometry/choice_route_adjust.odin','src/sim/numeric/choice_distance_adjust.odin','src/sim/geometry/choice_cross_adjust.odin','src/sim/numeric/choice_cross_adjust.odin','src/sim/geometry/choice_box_adjust.odin','src/sim/numeric/choice_box_adjust.odin','src/sim/geometry/choice_tactic_one.odin','src/sim/numeric/choice_tactic_one.odin','src/sim/geometry/choice_pressure_adjust.odin','src/sim/numeric/choice_pressure_values.odin','src/sim/geometry/choice_selector_adjust.odin','src/sim/numeric/choice_selector_score.odin','src/sim/geometry/goal_predicate.odin','src/sim/geometry/choice_action_adjust.odin','src/sim/geometry/action_direction.odin','src/sim/numeric/action_threshold.odin','src/sim/geometry/choice_density_adjust.odin','src/sim/numeric/choice_power.odin','src/sim/geometry/choice_lane_adjust.odin','src/sim/geometry/choice_neighbor_step.odin','src/sim/geometry/neighbor_choice.odin','tools/check_choice_caller/neighbor_replay.odin','src/sim/geometry/choice_attribute_gate.odin','src/sim/numeric/choice_position.odin','src/sim/geometry/choice_position_adjust.odin','src/sim/geometry/position_predicates.odin','src/sim/geometry/choice_manager_context.odin','src/sim/numeric/choice_manager.odin','src/sim/geometry/record_lookup.odin','src/sim/geometry/choice_goal_adjust.odin','src/sim/geometry/goal_predicate.odin','research/functions/corridor-choice-static.json','research/functions/external-lookup-static.json','research/experiments/choice-caller-audit.json','src/sim/numeric/dyadic.odin','src/sim/geometry/choice_reduction.odin','src/sim/records/external_lookup.odin','tools/check_choice_caller/external_replay.odin','tools/check_choice_caller/initial_replay.odin','src/sim/geometry/choice_initial.odin','src/sim/numeric/choice_initial.odin','src/sim/numeric/neighbor_score.odin','src/sim/numeric/angle_threshold.odin','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/choice_numeric_sites.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run_choice_caller.py','tools/check_choice_caller/main.odin','tools/choice_audit/build_relocations.py','tools/penalty_oracle/main.c','research/functions/choice-caller-relocations.json','research/functions/choice-caller-helper-static.json','research/functions/choice-angle-lookup-static.json','src/sim/random/traced.odin','src/sim/random/stream.odin']
    sources+=['src/sim/geometry/corridor.odin','src/sim/geometry/angle_corridor.odin','src/sim/geometry/minimum_distance.odin','src/sim/geometry/distance.odin','src/sim/geometry/forward_guards.odin']
    report=dict(mutation_filter=options.mutation_prefix or None,mutations_available=available_mutations,mutation_attempts_available=available_attempts,mutation_attempts=len(tests),date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='006C6A30',scope='Independent full original-function replay: initial guards, all reached candidate scores, helper composition, actual RNG bounds/results and complete stream, generated proposals and final winner/outputs/write in the explicit fixture domain',independent_full_caller=True,final_relation_coverage=final_relations,final_action_coverage=final_actions,final_precision_sensitive_fixtures=final_sensitive,near_checkpoints=near_reached,near_masks=near_masks,near_queries=near_queries,route_checkpoints=route_reached,route_masks=route_masks,cross_checkpoints=sum(len(c["initial"]) for c in cases),cross_coverage=cross_matrix,cross_masks=cross_masks,box_checkpoints=sum(len(c["initial"]) for c in cases),box_coverage=box_matrix,box_masks=box_masks,tactic_checkpoints=sum(len(c["initial"]) for c in cases),tactic_coverage=tactic_matrix,tactic_branches=tactic_branches,tactic_targeted_zero_draws=tactic_zero,pressure_checkpoints=sum(len(c["initial"]) for c in cases),pressure_coverage=pressure_matrix,pressure_branches=pressure_branches,selector_checkpoints=sum(len(c["initial"]) for c in cases),selector_coverage=selector_matrix,selector_branches=selector_branches,selector_integer_precision_sensitive_fixtures=selector_integer_sensitive,selector_raw_precision_sensitive_fixtures=selector_raw_sensitive,action_checkpoints=sum(len(c["initial"]) for c in cases),action_coverage=action_matrix,action_values=action_values,action_penalties=action_penalties,density_checkpoints=sum(len(c["initial"]) for c in cases),density_coverage=density_matrix,density_counts=density_counts,density_power_counts=power_counts,lane_checkpoints=sum(len(c["initial"]) for c in cases),lane_coverage=lane_matrix,lane_draw_patterns=lane_draw_patterns,neighbor_checkpoints=sum(len(c["initial"]) for c in cases),neighbor_coverage=neighbor_matrix,neighbor_branches=neighbor_branches,attribute_gate_checkpoints=sum(len(c["initial"]) for c in cases),attribute_gate_coverage=gate_matrix,attribute_gate_branches=gate_branches,attribute_gate_precision_sensitive_products=sum(len(set(pcs.values()))>1 for pcs in gate_thresholds.values()),position_checkpoints=sum(len(c["initial"]) for c in cases),position_tactical_coverage=position_matrix,position_attribute_input_sets=len(position_inputs),position_raw_precision_sensitive_inputs=position_raw_sensitive,position_integer_precision_sensitive_inputs=position_integer_sensitive,manager_identity_coverage=identity_matrix,manager_identity_fixture_cases=96,manager_checkpoints=sum(manager_branches.values()),manager_query_count_checkpoints=manager_branches,goal_branch_checkpoints=branch_matrix,goal_adjustment_checkpoints=sum(len(c["initial"]) for c in cases),goal_results={str(v):sum(e[5]==1 and e[6]==v for c in cases for e in c["initial"]) for v in range(3)},goal_skipped=sum(e[5]==0 for c in cases for e in c["initial"]),cases=3492,precision=[24,53,64],baseline_vs_observed_invocations=6984,baseline_vs_observed_mismatches=0,repeat_identical=True,selected_candidate_cases=winners,no_winner_cases=3492-winners,RNG_events=len(draws),recursive_events=sum(d[1]>0 for d in draws),maximum_events_per_call=max(c['row'][18] for c in cases),RNG_sites=[f'{a:08X}' for a in sites],uncovered_direct_RNG_sites=uncovered_rng,uncovered_numeric_sites=uncovered_numeric,initial_score_checkpoints=sum(len(c["initial"]) for c in cases),independent_initial_sequences=["006C6E5B","006C6ECD"],external_queries=len(external_events),generated_fixture_cases=96,generated_root_cases=72,generated_fixture_queries=len(generated_events),generated_helper_calls=helper_calls,proposal_events=proposal_events,tied_proposals=ties,accepted_proposals=sum(updates),maximum_winner_updates=max(updates),numeric_events=len(nums),numeric_sites=[f'{a:08X}' for a in numeric_sites],mutations_detected=mutations,relocations=269,input_arena_preserved_except_match_8eb2=True,original_control_and_stack_preserved=True,corpus_sha256=digest(original),random_table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Synthetic 1164-fixture matrix, each under three x87 precisions; covers finite pitch/attribute inputs, not all caller branches.','All direct RNG/ftol sites are observed; this does not establish all branch combinations.','Full-caller fixtures now include ordinary/reserve/generated roots, one-to-three parent transitions, retained old competition identities, both availability helpers, scores 399/400 and both query modes; not all record graph shapes are covered. Manager identity fixtures additionally cover null targets, no match, duplicate active/inactive ordering, and different subject/candidate sides.','Arena contains actual fixed-address pointer identities; module global setup is supplied by the fixture constructor and exact EXE, not a live process capture.','Native observation equals baseline final candidate, output bytes, score, RNG and complete arena; Independent production port generates scores, proposals and winner from raw/normalized inputs; this bounded corpus does not establish every valid input graph or live integration.','Shared PE loader patches an unrelated unused penalty fragment; no applicable helper is mocked.','No dispatcher extension or live equality claimed.'])
    (ROOT/('research/experiments/choice-caller-incremental-result.json' if options.mutation_prefix else 'research/experiments/choice-caller-acquisition-result.json')).write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','limitations')}))
if __name__=='__main__':main()
