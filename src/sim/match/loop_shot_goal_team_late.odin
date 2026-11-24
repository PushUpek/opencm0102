package match
import g "../geometry"
import rec "../records"

loop_goal_team_late :: proc(s:^Match_State,table:[]i32,p:int,side:u8,club_token:u32,club:[]u8,input:g.Goal_Team_Early_Input)->Loop_Off_Ball{
 a:=s.fixture.arena[:];late:=g.Goal_Team_Late_Input{early=input}
 if token:=read_u32(a,0xFF70C);token!=0{
  n:=int(read_u32(a,0xFF710));if n>128{return {subject=p}}
  ids:[128]i32;rows:[128]u32
  for j in 0..<n{rows[j]=read_u32(a,0xFF718+j*4);row,ok:=loop_record(a,rows[j],0x76);if !ok{return {subject=p}};ids[j]=read_i32(row,0)}
  index,ordered:=rec.domestic_standings_lookup(ids[:n],read_i32(club,0));if !ordered{return {ok=true,subject=p,boundary=0x004A4850}}
  if index>=0{row,ok:=loop_record(a,rows[index],0x76);if !ok{return {subject=p}};late.standing_present=true;copy(late.standing[:],row)}
 }
 value,ok:=g.goal_team_late(late,table);if !ok{return {subject=p}};s.model.random=value.random
 positive:=value.value
 if value.qualification{
  eligible,found:=loop_coach_league(s,club_token);if !found{return {ok=true,subject=p,boundary=0x0048F150}}
  if eligible{
   if read_u32(a,0xFF874)!=0x32525453||read_u32(a,0xFF878)==0{return {ok=true,subject=p,boundary=0x00757DA0}}
   current,known:=loop_record(a,read_u32(a,0xFF01C),8);if !known{return {subject=p}}
   story:=g.Goal_Team_Story_Input{code=input.code,club_id=read_i32(club,0)};copy(story.current[:],current)
   n:=int(read_u32(a,0xFF880));if n>len(a)/23{return {subject=p}}
   if n>0{raw,valid:=loop_record(a,read_u32(a,0xFF87C),n*23);if !valid{return {subject=p}};story.registry=([^][23]u8)(raw_data(raw))[:n]}
   for j in 0..<20{q:=PLAYERS+(int(side)*20+j)*STRIDE;copy(story.players[j][:],a[q:q+STRIDE])}
   positive,_=g.goal_team_story(story)
  }
 }
 // A positive predicate reaches the separate message/mark caller. Preserve
 // that boundary until its effects, rather than just this predicate, are ported.
 if positive{return {ok=true,subject=p,boundary=0x00708A46}}
 return {ok=true,subject=p}
}
