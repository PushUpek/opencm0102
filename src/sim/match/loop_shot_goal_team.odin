package match
import g "../geometry"
import rec "../records"

//006D4B70 through minute30, on a captured, sorted/cache-null DOM1 graph.
// No absent qualification or history context is treated as a false answer.
loop_goal_team_early :: proc(s:^Match_State,table:[]i32,p:int,side:u8,code:u32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];clock:=i16(read_u16(a,0x8ED0))
 if side>1||clock<0{return {subject=p}}
 if code<0x21A3||code>0x21AF{return {ok=true,subject=p,boundary=0x006D4B70}}
 marked:=read_u32(a,4*(int(code)+int(side)*1000)-0x7AE2)
 if marked!=0{return {ok=true,subject=p}}
 fixture_token:=read_u32(a,0x4792)
 meta,ok:=loop_record(a,fixture_token,0x50);if !ok{return {subject=p}}
 competition:=read_u32(meta,0x14);if competition==0{return {ok=true,subject=p}}
 if read_u32(a,0xFF700)!=0x314D4F44||read_u32(a,0xFF704)!=fixture_token{return {ok=true,subject=p,boundary=0x006D4C37}}
 league_token:=read_u32(a,0xFF708)
 if league_token!=0{
  league,known:=loop_record(a,league_token,0x40);if !known{return {subject=p}}
  stats_token:=read_u32(league,8)
  if stats_token!=0{
   if stats_token!=read_u32(a,0xFF70C){return {ok=true,subject=p,boundary=0x004A4850}}
   stats,found:=loop_record(a,stats_token,0x56A);if !found{return {subject=p}}
   count:=int(read_u32(a,0xFF710))
   if count>128||read_u32(stats,0x14)!=u32(count)||stats[0x18]!=255||read_u32(stats,0x566)!=0{return {ok=true,subject=p,boundary=0x004A4850}}
   ids:[128]i32
   for index in 0..<count{
    row,valid:=loop_record(a,read_u32(a,0xFF718+index*4),0x76);if !valid{return {subject=p}}
    ids[index]=read_i32(row,0)
   }
   _,ordered:=rec.domestic_standings_lookup(ids[:count],0)
   if !ordered{return {ok=true,subject=p,boundary=0x004A4850}}
  }
 }
 club_token:=read_u32(meta,0x1C+int(side)*4)
 club,known:=loop_record(a,club_token,0x245);if !known{return {subject=p}}
 //006D4C92 and the corresponding arms reject mismatched clubs before
 //any time-dependent path. Preserve sorted/cache-null lookup checks above.
 competition_matches:=read_u32(club,0x57)==competition
 league_matches:=read_u32(club,0x1DB)==read_u32(meta,0)
 if code==0x21A4||code==0x21A8{if !league_matches{return {ok=true,subject=p}}
 }else if !competition_matches{return {ok=true,subject=p}}
 if read_u32(a,0xFF324)<140&&clock/11>30{return {ok=true,subject=p,boundary=0x006D4B70}}
 input:=g.Goal_Team_Early_Input{code=code,marked=marked,competition_present=true,
  club_competition_matches=read_u32(club,0x57)==competition,club_league_matches=read_u32(club,0x1DB)==read_u32(meta,0),
  scores={side=side,mode=0,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))},
  clock=clock,random=s.model.random,precision=s.model.precision}
 if read_u32(a,0xFF324)>=140{return loop_goal_team_late(s,table,p,side,club_token,club,input)}
 value,valid:=g.goal_team_early(input,table)
 if !valid{return {subject=p}}
 s.model.random=value.random
 if value.qualification{
  eligible,found:=loop_coach_league(s,club_token)
  if !found{return {ok=true,subject=p,boundary=0x0048F150}}
  if eligible{return {ok=true,subject=p,boundary=0x00757DA0}}
 }
 return {ok=true,subject=p}
}

loop_goal_team_comments :: proc(s:^Match_State,table:[]i32,p:int,before_goal:g.Score_Context_Result)->Loop_Off_Ball {
 side:=s.fixture.arena[p+0x27]
 for code in u32(0x21A3)..=0x21AF {
  opposite:=code>=0x21A6&&code<=0x21A9||code==0x21AC||code>=0x21AE
  result:=loop_goal_team_early(s,table,p,opposite?u8(side==0):side,code)
  if !result.ok||result.boundary!=0{return result}
 }
 if read_u32(s.fixture.arena[:],0xFF324)>=118{return loop_shot_goal_finish(s,table,p,before_goal)}
 return {ok=true,subject=p,boundary=0x00708D16}
}
