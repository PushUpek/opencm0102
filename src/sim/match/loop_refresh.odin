package match

import l "../../legacy/match"
import penalty "../penalty"

// Static dependencies belong to the same held entry as the arena. The binding
// keeps database identities, not native pointer addresses or captured answers.
Loop_Refresh_Context :: struct {
 bundle: l.Refresh_Bundle,
 present: [40]bool,
 staff_record_ids: [40]i32,
 initial_arena_sha256: [64]u8,
 rows: []l.Source_Row,
 ids: []i32,
 ready: bool,
}

loop_refresh_identities_match :: proc(s:^Match_State,c:^Loop_Refresh_Context)->bool {
 a:=s.fixture.arena[:]
 for j in 0..<40 {
  token:=read_u32(a,PLAYERS+j*STRIDE+0x69)
  if !c.present[j] {if token!=0{return false};continue}
  staff,ok:=loop_record(a,token,110)
  if !ok||read_i32(staff,0)!=c.staff_record_ids[j]{return false}
 }
 meta,ok:=loop_record(a,read_u32(a,0x4792),0x42);if !ok{return false}
 for side in 0..<2 {
  club,valid:=loop_record(a,read_u32(meta,0x1C+side*4),4)
  if !valid||read_i32(club,0)!=c.bundle.clubs[side].id{return false}
 }
 return true
}

loop_refresh_context_init :: proc(s:^Match_State,c:^Loop_Refresh_Context)->bool {
 if c==nil||c.ready||c.bundle.limits.clubs<=0||c.bundle.limits.clubs>100_000||len(c.bundle.cases)==0||len(c.bundle.cases)>40{return false}
 if sha256_hex(s.fixture.arena[:])!=c.initial_arena_sha256{return false}
 if !loop_refresh_identities_match(s,c){return false}
 seen:[40]bool
 for v in c.bundle.cases {
  if v.index<0||v.index>=40||seen[v.index]||!c.present[v.index]||v.post.staff_id!=c.staff_record_ids[v.index]||int(v.x.side)!=v.index/20{return false}
  seen[v.index]=true
 }
 count:=0
 for v in c.bundle.staff_ids {if v.index<0||v.index>=1_000_000{return false};count=max(count,v.index+1)}
 for v in c.bundle.rows {if v.index<0||v.index>=int(c.bundle.limits.clubs)+32{return false}}
 c.rows=make([]l.Source_Row,int(c.bundle.limits.clubs)+32)
 c.ids=make([]i32,count)
 for v in c.bundle.rows {c.rows[v.index]=v.value}
 for v in c.bundle.staff_ids {c.ids[v.index]=v.value}
 c.ready=true
 return true
}

loop_refresh_context_close :: proc(c:^Loop_Refresh_Context) {
 if c==nil{return}
 delete(c.rows);delete(c.ids);c.rows=nil;c.ids=nil;c.ready=false
}

// 006EECB0: read all mutable inputs from the current arena. Keep PRNG and arena
// unchanged on rejection, so a missing dependency remains an explicit boundary.
loop_refresh_player :: proc(s:^Match_State,table:[]i32,p:int,update:bool)->bool {
 c:=s.loop_refresh_context
 if c==nil||!c.ready||p<PLAYERS||p>=PLAYERS+40*STRIDE||(p-PLAYERS)%STRIDE!=0{return false}
 if !loop_refresh_identities_match(s,c){return false}
 index:=(p-PLAYERS)/STRIDE;case_index:=-1
 for v,j in c.bundle.cases {if v.index==index{case_index=j;break}}
 if case_index<0{return false}
 v:=c.bundle.cases[case_index];a:=s.fixture.arena[:];side:=int(a[p+0x27]);slot:=int(i8(a[p+0x19]))
 if side!=index/20||slot<0||slot>=11||read_u32(a,p+0x19E)!=FIXTURE_BASE{return false}
 meta,ok:=loop_record(a,read_u32(a,0x4792),0x42);if !ok{return false}
 positions:l.Position_Context
 for team in 0..<2 {
  first,good:=loop_record(a,read_u32(a,0x8EBC+team*4),22);if !good{return false}
  second,valid:=loop_record(a,read_u32(a,0x8EC4+team*4),22);if !valid{return false}
  positions.counters[team]=a[0xAF+team]
  for j in 0..<11 {
   positions.tactics[team].first[j]=read_u16(first,j*2)
   positions.tactics[team].second[j]=read_u16(second,j*2)
   off:=0xAA6D+team*0x18E3+j*8
   positions.slot_flags[team][j]=u64(read_u32(a,off))|u64(read_u32(a,off+4))<<32
  }
 }
 players:=c.bundle.players
 for j in 0..<40 {
  if !c.present[j]{continue}
  q:=PLAYERS+j*STRIDE;team:=j/20
  if int(a[q+0x27])!=team{return false}
  staff,good:=loop_record(a,read_u32(a,q+0x69),110);if !good{return false}
  aux,valid:=loop_record(a,read_u32(a,q+0x6D),70);if !valid{return false}
  dst:=&players[team][j%20]
  dst.source.player_0d=i16(read_u16(aux,0xD));dst.source.player_2f=i8(aux[0x2F]);dst.source.staff_22=staff[0x22]
  dst.player_05=i16(read_u16(aux,5));dst.player_39=i8(aux[0x39]);dst.player_44=i8(aux[0x44])
  dst.age=i8(staff[0x18]);dst.staff_59=i8(staff[0x59]);dst.staff_5b=i8(staff[0x5B])
  current_slot:=int(i8(a[q+0x19]));dst.first_mask=0
  if current_slot>=0&&current_slot<11{dst.first_mask=positions.tactics[team].first[current_slot]}
 }
 staff,good:=loop_record(a,read_u32(a,p+0x69),110);if !good{return false}
 aux,valid:=loop_record(a,read_u32(a,p+0x6D),70);if !valid{return false}
 for byte,j in aux{v.skills[j]=i8(byte)}
 v.player_0d=i16(read_u16(aux,0xD));v.player_12=aux[0x12];v.other0d=v.player_0d
 v.field4d=transmute(f32)read_u32(a,p+0x4D)
 v.staff57=i8(staff[0x57]);v.staff5d=i8(staff[0x5D])
 v.context71.mode=i8(a[1]);v.context71.skill1b=i8(aux[0x1B]);v.context71.player44=i8(aux[0x44]);v.context71.player3d=i8(aux[0x3D])
 v.d5.skill3c=i8(aux[0x3C])
 v.f5.player11=i8(aux[0x11]);v.f5.player13=i8(aux[0x13]);v.f5.player14=i8(aux[0x14]);v.f5.player15=i8(aux[0x15])
 v.post.staff_5b=i8(staff[0x5B]);v.post.staff_5a=i8(staff[0x5A]);v.post.age=i8(staff[0x18])
 v.post.has_other=read_u32(staff,0x61)!=0;v.post.other_44=i8(aux[0x44]);v.post.other_0b=i16(read_u16(aux,0xB))
 v.relation_context.staff59=i8(staff[0x59]);v.relation_context.staff5b=i8(staff[0x5B])
 v.penalty.update_state=update;v.penalty.team_counter=positions.counters[side];v.penalty.tactical_flag=positions.slot_flags[side][slot]&0x200000!=0
 for &attribute,j in v.penalty.attributes{attribute=aux[0xF+j]}
 x:=v.x;w:=v.working
 x.club=c.bundle.clubs[side];x.limits=c.bundle.limits;x.rows=c.rows;x.staff_ids=c.ids;x.players=players
 x.alternate=meta[0x40+side]==0
 x.field_33=i16(read_u16(a,p+0x33));x.field_31=i16(read_u16(a,p+0x31));x.team_field_1ce=i16(read_u16(a,0x1CE+side*2))
 x.staff_58=i8(staff[0x58]);x.staff_5b=i8(staff[0x5B]);x.player_2c=i8(aux[0x2C]);x.counter=i8(a[0x1AD+side]);x.match_phase=a[0]
 x.current.player_05=i16(read_u16(aux,5));x.current.player_07=i16(read_u16(aux,7));x.current.player_0d=v.player_0d
 x.current.player_21=i8(aux[0x21]);x.current.player_0f=i8(aux[0xF]);x.current.staff_age=i8(staff[0x18]);x.current.staff_5a=i8(staff[0x5A])
 x.current.field_100=i8(a[p+0x100]);x.current.field_17=i8(a[p+0x17]);x.current.field_118=i8(a[p+0x118]);x.current.field_119=i8(a[p+0x119])
 x.current.first_mask=positions.tactics[side].first[slot];x.current.record_type=meta[0x3A]
 w.skill=i8(aux[0x1E]);w.player={i8(slot),i8(a[p+0x1A]),i8(side)}
 w.clubs=c.bundle.clubs;w.managers=c.bundle.managers;w.human_states=c.bundle.human_states
 relation:=v.relation_context;if v.has_relations{relation.relations=&v.relations}
 precision:=penalty.Precision(s.model.precision)
 prefix,prefix_ok:=l.refresh_pipeline(&x,precision);if !prefix_ok{return false}
 state:=s.model.random;k:=v.skills
 caller,accepted:=l.refresh_caller(&x,&w,&positions,k[0x23],k[0x24],k[0x26],k[0x27],k[0x2a],k[0x2b],k[0x31],k[0x32],k[0x33],k[0x35],k[0x37],k[0x38],k[0x39],k[0x3a],k[0x3e],k[0x41],v.player_0d,v.player_12,v.manager_0e,k[0x43],v.context71,k[0x1d],k[0x1c],k[0x1f],k[0x20],k[0x22],k[0x28],k[0x29],k[0x2e],k[0x36],v.d5,k[0x3f],k[0x40],k[0x42],v.f5,v.post,&state,table,v.staff57,v.staff5d,v.other0d,meta[0x40],relation,c.bundle.identities,meta[0x41],v.balance,v.penalty,v.field4d,precision)
 if !accepted{return false}
 auxiliary:=caller.previous;penalty:=auxiliary.previous;derived:=penalty.previous
 complete:=derived.previous.previous.previous
 put_u16(a,p+0x3B,u16(prefix.common));put_u16(a,p+0x37,u16(penalty.penalty))
 for value,j in complete.values{put_u32(a,p+0x71+j*4,transmute(u32)value)}
 for value,j in derived.final{put_u16(a,p+0x11A+j*2,u16(value))}
 for value,j in auxiliary.auxiliary{a[p+0x10E+j]=value}
 for value,j in caller.rolls.values{a[p+0x104+j]=value}
 a[0xAF+side]=penalty.team_counter;s.model.random=state
 return true
}
