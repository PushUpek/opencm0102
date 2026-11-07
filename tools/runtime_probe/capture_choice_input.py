#!/usr/bin/env python3
"""Read raw full-choice dependencies while the original entry debug event is held."""
import struct
from capture_session import Reader

def u32(b,o=0):return struct.unpack_from('<I',b,o)[0]
def i32(b,o=0):return struct.unpack_from('<i',b,o)[0]
def i16(b,o=0):return struct.unpack_from('<h',b,o)[0]
def i8(b,o=0):return struct.unpack_from('<b',b,o)[0]

def capture_choice(wine,pid,entry,full_eligibility=False,all_sources=False):
    reader=Reader(wine,pid);base=entry['match'];code=entry['code_base'];records=[]
    def get(label,address,size):
        assert address and 0<size<=2000000,(label,address,size)
        plan=[(f'{label}-{o}',address+o,min(4096,size-o)) for o in range(0,size,4096)]
        rows=reader.read(plan);records.extend(rows);return b''.join(bytes.fromhex(r['hex']) for r in rows)
    def module(label,address,size):return get(label,code+address-0x400000,size)
    raw=get('match',base,65536)
    assert [u32(raw,0x8ebc+4*i) for i in range(4)]==[base+o for o in (0x930f,0xabf2,0x9330,0xac13)] or code!=0x400000
    limits=module('limits',0xae2350,0x18);extra,clubs,staff=u32(limits),u32(limits,12),u32(limits,20)
    assert 0<=2*extra<=clubs<=100000 and 16<=staff<=1000000
    staff_base=u32(module('staff-base',0xae23bc,4));opaque={}
    def token(pointer):
        if not pointer:return 0
        delta=pointer-staff_base
        if delta>=0 and delta%110==0 and delta//110<staff:return delta//110+1
        if pointer not in opaque:opaque[pointer]=0x80000000+len(opaque)
        return opaque[pointer]
    def player_index(pointer):
        delta=pointer-base-0x4796;assert delta>=0 and delta%446==0 and delta//446<40,hex(pointer)
        return delta//446
    carrier=u32(raw,0xf582)
    players=[];staff_records={};staff_plan=[]
    for i in range(40):
        b=raw[0x4796+i*446:0x4796+(i+1)*446];pointer=u32(b,0x69)
        players.append(dict(data=list(b),record=token(pointer)))
        if pointer and pointer not in staff_records:
            staff_records[pointer]=None;staff_plan.append((f'staff-{i}',pointer,110))
    if not carrier and all_sources:
        # The template needs a subject, while continuous replay selects each
        # actual caller from the per-player contexts and the original arena.
        subject=next(i for i in range(40)
                     if 0 <= i8(raw,0x4796+i*446+0x19) < 11
                     and u32(raw,0x4796+i*446+0x69) and u32(raw,0x4796+i*446+0x6d))
    else:
        subject=player_index(carrier)
    staff_rows=reader.read(staff_plan);records.extend(staff_rows)
    for row in staff_rows:staff_records[row['address']]=bytes.fromhex(row['hex'])
    source=bytes(players[subject]['data']);sr=staff_records[u32(source,0x69)]
    aux=get('source-aux',u32(source,0x6d),0x3c);players[subject].update(aux30=i8(aux,0x30),aux3b=i8(aux,0x3b))
    model=dict(players=players,subject=subject,match_side=raw[0x8eae],state=i8(raw,0x8ea9),line_af=raw[0x8eaf],line_b0=raw[0x8eb0],match_angle=i16(raw,0x8ed8),source_trait=i8(sr,0x5b))
    model['angles']=list(struct.unpack('<407h',module('angles',0xb67c30-203*2,407*2)))
    class_rows=reader.read([(f'class-{i}',code+a-0x400000,4) for i,a in enumerate((0x9cf2e4,0x9cf45c,0x9cf510,0x9cf3e4,0x9cf2dc,0x9cf408,0x9cf4a8,0x9cf2c0,0x9cf314))]);records.extend(class_rows)
    model['class_ids']=[i32(bytes.fromhex(row['hex'])) for row in class_rows]
    class_ptr=u32(sr,0x1a);model.update(class_present=bool(class_ptr),class_id=i32(get('source-class',class_ptr,4)) if class_ptr else 0)
    relation=u32(sr,0x65);relations=dict(present=bool(relation),positive=[0]*3,negative=[0]*3)
    if relation:
        b=get('source-relations',relation,0x34)
        relations.update(positive=[token(u32(b,0x1c+j*4)) for j in range(3)],negative=[token(u32(b,0x28+j*4)) for j in range(3)])
    model['relations']=relations
    model.update(tactics=[],flags=[],cells=[],roster_records=[],roster_slots=[],match_tactics=[])
    for side in range(2):
        t=get(f'tactics-{side}',u32(raw,0x8ebc+side*4),22);model['tactics'].append(list(struct.unpack('<11H',t)))
        model['flags'].append([struct.unpack_from('<Q',raw,0xaa6d+side*0x18e3+(j-128)*8)[0] for j in range(256)])
        model['match_tactics'].append(u32(raw,0x9766+side*0x18e3))
        roster=get(f'roster-{side}',u32(raw,0x9032+side*208+0x23),20*446)
        model['roster_records'].append([token(u32(roster,j*446+0x69)) for j in range(20)])
        model['roster_slots'].append([i8(roster,j*446+0x19) for j in range(20)])
        cells=[]
        for j in range(108):
            at=0x215e+j*90;count=i8(raw,at+0x58+side);assert count<=11
            ids=[player_index(u32(raw,at+side*44+k*4)) for k in range(max(0,count))]
            cells.append(dict(count=count,ids=ids+[0]*(11-len(ids))))
        model['cells'].append(cells)
    fixture=get('fixture',u32(raw,0x4792),0x42);cp=u32(fixture,0x14)
    model.update(has_context=bool(cp),context_word=i16(get('context',cp,0x6b),0x69) if cp else 0)
    manager=u32(module('manager',0xde1d08,4));rows=u32(get('manager-rows',manager+0x601,4))
    entries_raw=get('manager-table',rows,(clubs+32)*145)
    entries=[[i32(entries_raw,j*145+0x56),i32(entries_raw,j*145+0x5a)] for j in range(clubs+32)]
    external=[]
    for side in range(2):
        nodes=[];competitions=[];comp_ids={};mapping={};availability=[];cursor=u32(fixture,0x1c+side*4);initial=True;retained=None
        seen=set()
        while True:
            assert cursor not in seen and len(seen)<32;seen.add(cursor)
            b=get(f'club-{side}-{len(nodes)}',cursor,0xd3);id=i32(b);parent_ptr=u32(b,0x53);comp=u32(b,0xcf)
            if comp and comp not in comp_ids:
                comp_ids[comp]=len(competitions);competitions.append(dict(year=i32(get(f'competition-{side}-{comp}',comp,4)),has_owner=False,owner_score=0))
            ci=comp_ids.get(comp,-1);parent_id=i32(get(f'parent-ref-{side}-{len(nodes)}',parent_ptr,4)) if id>=clubs-extra and parent_ptr else 0
            nodes.append(dict(id=id,parent_id=parent_id,competition=ci))
            if retained is None and comp:retained=comp
            if comp and comp==retained and competitions[ci]['year']>=staff-16:
                if not initial or full_eligibility:
                    calendar=u32(module('calendar-root',0xb63c98,4));h=get('calendar-header',calendar,8);states,n=struct.unpack('<Ii',h);assert 1<=n<=32
                    if full_eligibility:
                        rows=reader.read([(f'availability-{j}-0',states+j*42735+0x9a05,2) for j in range(n)]);records.extend(rows)
                        availability=[list(bytes.fromhex(r['hex'])) for r in rows]
                    else:availability=[list(get(f'availability-{j}',states+j*42735+0x9a05,2)) for j in range(n)]
                    cb=get(f'competition-owner-{side}',comp,0x28);owner=u32(cb,0x24)
                    if owner:
                        score_ptr=u32(get(f'owner-{side}',owner,0x57),0x53);competitions[ci].update(has_owner=True,owner_score=i32(get(f'owner-score-{side}',score_ptr,0x8c),0x88))
                    idx=competitions[ci]['year']-staff+16;assert 0<=idx<len(availability)
                    available=availability[idx][0]!=0
                    if id>=clubs-2*extra:available=availability[idx][1]!=0 and (not competitions[ci]['has_owner'] or competitions[ci]['owner_score']>=400)
                    if not available and id>=clubs-extra:pass
                    elif not full_eligibility:break
                elif not full_eligibility:break
            if id<clubs-extra:break
            index=parent_id-2*extra+clubs;assert 0<=index<1000000
            generated=u32(module('generated-table',0xae23b4,4));cursor=generated+index*581;mapping[index]=len(nodes);initial=False
        generated_map=[0]*(max(mapping,default=-1)+1)
        for key,value in mapping.items():generated_map[key]=value
        external.append(dict(clubs=nodes,competitions=competitions,availability=availability,generated=generated_map,entries=entries,record_count=staff,base_count=clubs,generated_count=extra,year=staff,subject=0,mode=int(fixture[0x40+side]==0)))
    model['external']=external

    source_contexts=[]
    if all_sources:
        source_plan=[]
        for j,player in enumerate(players):
            pointer=u32(bytes(player['data']),0x69)
            if not pointer:
                continue
            staff_data=staff_records[pointer]
            class_pointer,relation_pointer=u32(staff_data,0x1a),u32(staff_data,0x65)
            if class_pointer:
                source_plan.append((f'all-class-{j}-0',class_pointer,4))
            if relation_pointer:
                source_plan.append((f'all-relations-{j}-0',relation_pointer,0x34))
        source_rows=reader.read(source_plan)
        records.extend(source_rows)
        source_data={row['label']:bytes.fromhex(row['hex']) for row in source_rows}
        for j,player in enumerate(players):
            raw_player=bytes(player['data']);pointer=u32(raw_player,0x69)
            context=dict(present=bool(pointer),class_present=False,class_id=0,source_trait=0,relations=dict(present=False,positive=[0]*3,negative=[0]*3))
            if pointer:
                staff_data=staff_records[pointer];class_pointer=u32(staff_data,0x1a);relation_pointer=u32(staff_data,0x65)
                context.update(source_trait=i8(staff_data,0x5b),class_present=bool(class_pointer),class_id=i32(source_data[f'all-class-{j}-0']) if class_pointer else 0)
                if relation_pointer:
                    relation_data=source_data[f'all-relations-{j}-0']
                    context['relations']=dict(present=True,positive=[token(u32(relation_data,0x1c+k*4)) for k in range(3)],negative=[token(u32(relation_data,0x28+k*4)) for k in range(3)])
            source_contexts.append(context)
    table=module('random-table',0xaa2454,51000*4)
    assert reader.read([(r['label'],r['address'],r['size']) for r in records])==records,'entry-held dependency reads differ'
    return dict(model=model,records=records,source_contexts=source_contexts,opaque_record_tokens=opaque),table
