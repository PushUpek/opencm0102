package match

// Real 006CD490 ball-out branches, shared by flight and carrier movement.
loop_follow_ball :: proc(s:^Match_State,table:[]i32,p:int,side:i8)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if a[0x8EB2]==0&&i8(a[0x8EA7])>=0&&i8(a[0x8EA7])<9&&(i8(a[0x8EA8])<0||i8(a[0x8EA8])>=12)&&
    (read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006CD490){return {ok=true,subject=p,boundary=0x006CD490}}
 follow:=action_follow(a,side);if !follow.ok{return {subject=p}}
 if follow.commentary!=0{
  s.loop_action_message={u32(follow.commentary),FIXTURE_BASE,255,u32(u8(follow.commentary_arg)),255,255,0,1}
  if s.loop_checkpoint==0x006CD5DF{return {ok=true,subject=p,boundary=0x006CD5DF}}
  queued:=loop_commentary_apply(s,table,p,s.loop_action_message);if !queued.ok||queued.boundary!=0{return queued}
 }
 return {ok=true,subject=p}
}
