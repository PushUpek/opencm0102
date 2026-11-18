package match
import p "../penalty"
import d "../../legacy/date"
import l "../../legacy/match"

//006E18D0..006E192C: choose the signed16 maximum in roster order, then
//00897760 changes the mutable source row from its captured raw staff indices.
loop_coach_captain :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];ctx:=s.loop_refresh_context
 if ctx==nil||!ctx.ready||!loop_refresh_identities_match(s,ctx){return {ok=true,boundary=0x00897760}}
 team:=0x9032+side*0xD0
 club,valid:=loop_record(a,read_u32(a,team+0x2F),581)
 today,date_ok:=loop_record(a,read_u32(a,0xFF01C),8);if !valid||!date_ok{return {}}
 selected:=-1;best:=i16(0)
 for j in 0..<20{
  player:=PLAYERS+(side*20+j)*STRIDE;if i8(a[player+0x19])<0{continue}
  staff,good:=loop_record(a,read_u32(a,player+0x69),110);if !good{return {}}
  info,found:=loop_record(a,read_u32(staff,0x61),70);if !found{return {}}
  link,_,_,link_ok:=loop_team_link(s,player);if !link_ok{return {ok=true,boundary=0x004CF5F0}}
  input:=p.Refresh_Source_Input{player_0d=i16(read_u16(info,0xD)),player_2f=i8(info[0x2F]),club_80=i16(read_u16(club,0x80)),staff_22=staff[0x22],
   modern_club=read_i32(club,0)>=ctx.bundle.limits.clubs-2*ctx.bundle.limits.extra_clubs,
   date_difference=d.difference({i16(read_u16(today,0)),read_u16(today,2)},{i16(read_u16(staff,0x3E)),read_u16(staff,0x40)}),has_link=len(link)==80}
  if input.has_link{
   input.link_44=i8(link[0x44]);input.packed_4f=link[0x4F]
   //0053CE90 guards the club allocation threshold, not the national-team
   // classification used later by0053B900.
   if read_i32(club,0)<ctx.bundle.limits.clubs&&read_i32(staff,0)<ctx.bundle.limits.staff{input.link_adjustment=i8(link[0x4F]&15)-10}
  }
  score,ok:=p.captain_score(input,i8(staff[0x18]),i8(staff[0x59]),i8(staff[0x5B]),p.Precision(s.model.precision));if !ok{return {ok=true,boundary=0x006E1CF0}}
  if selected<0||score>best{selected=j;best=score}
 }
 if selected<0{return {ok=true,boundary=0x00897760}}
 row,found:=l.source_row_index(ctx.bundle.clubs[side],a[team+0x19]!=0,ctx.bundle.limits)
 if !found{return {ok=true,boundary=0x008982B0}}
 if row!= -1{
  captured:=false;for v in ctx.bundle.rows{if v.index==int(row){captured=true;break}}
  if !captured||row<0||int(row)>=len(ctx.rows){return {ok=true,boundary=0x00897760}}
  _,ok:=l.set_source_slot(ctx.bundle.clubs[side],a[team+0x19]!=0,selected,ctx.bundle.limits,ctx.rows);if !ok{return {ok=true,boundary=0x00897760}}
 }
 if read_u32(a,0xFF324)>=134{return loop_coach_choose_formation(s,table,side)}
 return {ok=true,boundary=0x006E1AA0}
}
