package match
import l "../../legacy/match"
import t "../../legacy/tactics"
import d "../../legacy/date"
import p "../penalty"
import r "../random"
import g "../geometry"

// Raw direct-link subset of004CF5A0/004CF5F0. The opt-in115 metadata
// identifies captured database rows; no ratings or lookup answers are supplied.
loop_team_link :: proc(s:^Match_State,player:int)->(link:[]u8,club:[]u8,index:i32,ok:bool){
 a:=s.fixture.arena[:];index= -1
 if read_u32(a,0xFF800)!=0x31524343{return}
 staff,valid:=loop_record(a,read_u32(a,player+0x69),110);if !valid{return}
 if read_i32(staff,0)>=read_i32(a,0xFF174)||read_u32(a,0xFF814)==0{ok=true;return}
 count:=int(read_u32(a,0xFF810));if count<0||count>40{return}
 rows,found:=loop_record(a,read_u32(a,0xFF80C),count*36);if !found{return}
 for j in 0..<count{row:=rows[j*36:][:36];if read_u32(row,0)!=read_u32(staff,0){continue}
  database,good:=loop_record(a,read_u32(row,4),79);if !good{return}
  index=read_i32(database,0);if index<0{ok=true;return}
  if index!=read_i32(row,8){return}
  link,good=loop_record(a,read_u32(row,12),80);if !good{return}
  // The reached links belong to the player's fixture club. Reject other
  // clubs before trying to reconstruct an uncaptured club-table entry.
  fixture,fixture_ok:=loop_record(a,read_u32(a,0x4792),0x42);if !fixture_ok{return}
  side:=int(a[player+0x27]);if side>1{return}
  club,good=loop_record(a,read_u32(fixture,0x1C+side*4),581)
  if !good||read_u32(club,0)!=read_u32(link,4){return}
  ok=true;return
 }
 return
}

//006EBD70 from raw current staff/info/club/link/date records.
loop_team_source :: proc(s:^Match_State,player:int,link,club:[]u8)->(i8,bool){
 a:=s.fixture.arena[:];c:=s.loop_refresh_context;if c==nil||!c.ready{return 0,false}
 current_club:=club
 if len(current_club)!=581&&read_u32(a,0xFF324)>=129{
  //006EBD70 still reads the player's fixture club when004CF5F0 has
  //no link. A missing link must not turn that independent club into NULL.
  side:=int(a[player+0x27]);if side>1{return 0,false}
  fixture,known:=loop_record(a,read_u32(a,0x4792),0x24);if !known{return 0,false}
  club_ok:bool;current_club,club_ok=loop_record(a,read_u32(fixture,0x1C+side*4),581)
  if !club_ok{return 0,false}
 }
 if len(current_club)!=581{return 0,false}
 staff,good:=loop_record(a,read_u32(a,player+0x69),110);info,valid:=loop_record(a,read_u32(a,player+0x6D),70)
 today,date_ok:=loop_record(a,read_u32(a,0xFF01C),8);if !good||!valid||!date_ok{return 0,false}
 x:=p.Refresh_Source_Input{player_0d=i16(read_u16(info,0xD)),player_2f=i8(info[0x2F]),club_80=i16(read_u16(current_club,0x80)),staff_22=staff[0x22],
  modern_club=read_i32(current_club,0)>=c.bundle.limits.clubs-2*c.bundle.limits.extra_clubs,
  date_difference=d.difference({i16(read_u16(today,0)),read_u16(today,2)},{i16(read_u16(staff,0x3E)),read_u16(staff,0x40)}),has_link=len(link)==80}
 if x.has_link{x.link_44=i8(link[0x44]);x.packed_4f=link[0x4F];if !x.modern_club&&read_i32(staff,0)<c.bundle.limits.staff{x.link_adjustment=i8(link[0x4F]&15)-10}}
 return p.refresh_source(x,p.Precision(s.model.precision))
}

//006BBB60. Duplicate-position penalties use ADD rather than OR. Random draws
// short-circuit in native order, before the per-player006EECB0 refresh pass.
loop_team_refresh :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];c:=s.loop_refresh_context
 if side<0||side>1||c==nil||!c.ready||!loop_refresh_identities_match(s,c){return {ok=true,boundary=0x006BBB60}}
 fixture,valid:=loop_record(a,read_u32(a,0x4792),0x42);if !valid{return {}}
 captain,found:=l.select_source_slot(c.bundle.clubs[side],fixture[0x40+side]==0,false,c.bundle.limits,c.rows,c.ids)
 if !found||captain<0||captain>=20{return {ok=true,boundary=0x00897590}}
 put_u16(a,0x1CE+side*2,0);a[0xAF+side]=0;mask:=u32(0)
 for j in 0..<20{
  player:=PLAYERS+(side*20+j)*STRIDE;if i8(a[player+0x19])<0{continue}
  role:=role_query(a,0,player);bit:=t.formation_bit(role)
  if mask&bit!=0{put_u16(a,0x1CE+side*2,read_u16(a,0x1CE+side*2)-500)};mask+=bit
  link,club,index,link_ok:=loop_team_link(s,player);if !link_ok{return {ok=true,boundary=0x004CF5F0,subject=player}}
  //Retain the adapter lookup diagnostic, including a NULL result.
  token:=u32(0);if index>=0{count:=int(read_u32(a,0xFF810));rows,_:=loop_record(a,read_u32(a,0xFF80C),count*36);staff,_:=loop_record(a,read_u32(a,player+0x69),110);for k in 0..<count{if read_u32(rows,k*36)==read_u32(staff,0){token=read_u32(rows,k*36+12);break}}}
  loop_link_diagnostic(s,token,index)
  staff,staff_ok:=loop_record(a,read_u32(a,player+0x69),110);info,info_ok:=loop_record(a,read_u32(a,player+0x6D),70);if !staff_ok||!info_ok{return {}}
  eligible:=len(link)==80&&len(club)==581
  if eligible{draw,ok:=r.bounded(&s.model.random,table,20,s.model.precision);if !ok{return {}};eligible=i32(i8(info[0x2F]))>draw}
  if eligible{draw,ok:=r.bounded(&s.model.random,table,7000,s.model.precision);if !ok{return {}};eligible=i32(i16(read_u16(info,0xB)))>draw}
  if eligible{draw,ok:=r.bounded(&s.model.random,table,6,s.model.precision);if !ok{return {}};eligible=i32(i8(staff[0x5B]))<draw}
  if eligible{eligible=i16(read_u16(info,0xB))>i16(read_u16(club,0x80)-750)&&read_u32(link,0x45)&0x17A0B!=0}
  if eligible{
   multiplier:=i32(-3)
   if j!=int(captain){draw,ok:=r.bounded(&s.model.random,table,i32(i8(staff[0x5B])),s.model.precision);if !ok{return {}};multiplier=draw==0?i32(-2):i32(-1)}
   value,ok:=loop_team_source(s,player,link,club);if !ok{return {ok=true,boundary=0x006EBD70}}
   put_u16(a,0x1CE+side*2,read_u16(a,0x1CE+side*2)+u16(multiplier*i32(value)))
  }
  if j!=int(captain){value,ok:=loop_team_source(s,player,link,club);if !ok{return {ok=true,boundary=0x006EBD70}};put_u16(a,0x1CE+side*2,read_u16(a,0x1CE+side*2)+u16(i16(value)))}
 }
 for j in 0..<20{player:=PLAYERS+(side*20+j)*STRIDE;if i8(a[player+0x19])>=0&&!loop_refresh_player(s,table,player,true){return {ok=true,boundary=0x006EECB0,subject=player}}}
 distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
 slots:=refresh_role_slots_auto(a,0,distances[:]);if !slots.ok{return {ok=true,boundary=0x006BBF60}}
 return {ok=true}
}

// Direct004CF5A0 is read-only. These values are adapter diagnostics, not
// simulated native bytes; older replay capabilities retain their old layout.
loop_link_diagnostic :: proc(s:^Match_State,token:u32,index:i32){
 a:=s.fixture.arena[:]
 if read_u32(a,0xFF324)>=138{s.loop_link_trace={1,token,transmute(u32)index};return}
 put_u32(a,0xFF818,1);put_u32(a,0xFF81C,token);put_u32(a,0xFF820,transmute(u32)index)
}
