package match
import records "../records"
import g "../geometry"

// 006DF460..006DF4F1: club WORDs and the first active player's actual caller ABI.
// RST1 means these typed raw dependencies were supplied, never an absent=NULL guess.
loop_restart_rating_entry :: proc(s:^Match_State,team:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if read_u32(a,team+0x12)!=FIXTURE_BASE{return {}}
 for side in 0..<2 {
  club,ok:=loop_record(a,read_u32(a,team+0x2F+side*4),0x82);if !ok{return {}}
  s.loop_rating_clubs[side]=read_u16(club,0x80)
 }
 if a[0x8EA5]==0{return {ok=true,boundary=0x006DF59D}}
 sums:[2]i32;s.loop_rating_count=0;s.loop_rating_values={}
 for side in 0..<2 {for slot in 0..<20 {
  p:=PLAYERS+(side*20+slot)*STRIDE
  if i8(a[p+0x19])<0{continue}
  s.loop_rating_args={read_u32(a,team+0x1B),read_u32(a,p+0x69),read_u32(a,team+0x2F),2,0xFFFFFFFF}
  if (s.loop_checkpoint==0x006E86D0&&(!s.loop_checkpoint_restart_team1||team!=0x9032))||read_u32(a,0xFF130)!=0x31544152{return {ok=true,subject=p,boundary=0x006E86D0}}
  value,ok:=loop_restart_player_rating(s);if !ok{return {ok=true,subject=p,boundary=0x006E86D0}}
  s.loop_rating_values[side*20+slot]=value;s.loop_rating_count+=1;sums[side]+=i32(value)
 }}
 if a[team+0x18]==0{s.loop_rating_totals={sums[0]*50/11,sums[1]*50/11}}else{s.loop_rating_totals={sums[1]*50/11,sums[0]*50/11}}
 if s.loop_checkpoint==0x006DF59D&&(!s.loop_checkpoint_restart_team1||team!=0x9032){return {ok=true,boundary=0x006DF59D}}
 fixture,ok:=loop_record(a,read_u32(a,0x4792),0x50);if !ok{return {}}
 score:=g.score_context({side=a[team+0x18],mode=0,home=a[0xF5BD],away=a[0xF5F3],previous_home=fixture[0x4B],previous_away=fixture[0x4C],fixture_type=i16(read_u16(fixture,0x30)),flags=read_u16(fixture,0x38),period=i16(read_u16(a,0x8ED4))})
 for value,j in score.values{s.loop_rating_context[j]=value};s.loop_rating_context[5]=score.returned
 if s.loop_checkpoint==0x006DF5C4{return {ok=true,boundary=0x006DF5C4}}
 return loop_restart_factor_prefix(s,team)
}

// Only captured raw record fields enter the independently checked arithmetic.
loop_restart_player_rating :: proc(s:^Match_State)->(i16,bool) {
 a:=s.fixture.arena[:];args:=s.loop_rating_args
 staff,ok:=loop_record(a,args[1],110);if !ok{return 0,false}
 info,valid:=loop_record(a,read_u32(staff,0x61),16);if !valid{return 0,false}
 club,club_ok:=loop_record(a,args[2],0xD3);if !club_ok{return 0,false}
 coach:=args[0];partner:=coach;if partner==0{partner=read_u32(club,0xCF)}
 i:=records.Player_Rating_Input{seed=read_u32(a,0xFF134),player_id=read_u32(staff,0),coach_present=coach!=0,owner_present=partner!=0&&coach==0,mode=u8(args[3]),supplied=i16(args[4]),current=i16(read_u16(info,5)),potential=i16(read_u16(info,7)),relation9=i16(read_u16(info,9)),relation11=i16(read_u16(info,11)),relation13=i16(read_u16(info,13)),age=i8(staff[0x18]),role=info[0xF],player_club=read_u32(staff,0x39),player_nation=read_u32(staff,0x1A),precision=s.model.precision}
 if i.player_club!=0{record,good:=loop_record(a,i.player_club,0x57);if !good{return 0,false};i.player_country=read_u32(record,0x53)}
 if partner!=0{
  record,good:=loop_record(a,partner,110);if !good{return 0,false}
  i.coach_club=read_u32(record,0x39);i.coach_nation=read_u32(record,0x1A);i.coach_secondary=read_u32(record,0x1E);i.partner_id=read_u32(record,0)
  if i.coach_club!=0{record,valid:=loop_record(a,i.coach_club,0x82);if !valid{return 0,false};i.coach_country=read_u32(record,0x53);i.coach_club_rating=i16(read_u16(record,0x80))}
 }
 if coach!=0{
  record,good:=loop_record(a,coach,110);if !good{return 0,false};i.coach_id=read_u32(record,0)
  manager:=read_u32(record,0x69);i.manager_present=manager!=0
  if manager!=0{detail,valid:=loop_record(a,manager,34);if !valid{return 0,false};i.manager04=i16(read_u16(detail,4));i.manager17=i8(detail[0x17]);i.manager18=i8(detail[0x18])}
 }
 if read_u32(a,0xFF170)==0x3154414E {
  i.eligibility_present=true;i.staff_limit=read_u32(a,0xFF174)
  for &value,j in i.nation_ids{value=read_u32(a,0xFF178+j*4)}
  tokens:=[4]u32{i.player_nation,i.coach_nation,i.coach_secondary,i.player_country};ids:[4]u32
  for token,j in tokens{if token!=0{nation,valid:=loop_record(a,token,4);if !valid{return 0,false};ids[j]=read_u32(nation,0)}}
  i.player_nation_id=ids[0];i.coach_nation_id=ids[1];i.coach_secondary_id=ids[2];i.player_country_id=ids[3]
 }
 result,good:=records.player_rating(i);return result.value,good
}
