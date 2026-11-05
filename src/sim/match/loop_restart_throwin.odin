package match
import g "../geometry"
import n "../numeric"

// 006C4290 with literal mode-2 006CEB90 selection. Other restart modes keep
// their own boundaries. All state writes remain in the same match arena.
loop_restart_throwin :: proc(s:^Match_State)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=int(i8(a[0x8EAE]));if side<0||side>1{return {}}
 a[0xF5C8+side*0x36]+=1
 a[0x8EA7]=u8(clamp(i8(a[0x8EA7]),0,8));a[0x8EA8]=u8(clamp(i8(a[0x8EA8]),0,11))
 best:=-1;score:=i16(-1);keeper:=read_u32(a,0xF59E+side*4)
 for slot in 0..<20 {
  p:=PLAYERS+(side*20+slot)*STRIDE
  if i8(a[p+0x19])<0||FIXTURE_BASE+u32(p)==keeper{continue}
  if i8(a[p+0x19])>10||read_u32(a,p+0x6D)==0{a[p+0x19]=255;continue}
  distance,ok:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),i8(a[0x8EA7]),i8(a[0x8EA8]));if !ok{return {ok=true,boundary=0x006CEB90}}
  d,valid:=n.sb_f32(transmute(u32)distance);if !valid{return {}}
  ability,finite:=n.sb_f32(read_u32(a,p+0xE9));if !finite{return {ok=true,boundary=0x006CEB90}}
  doubled:=n.sb_add(d,d,s.model.precision)
  value:=i16(n.sb_ftol(n.sb_sub(ability,doubled,s.model.precision)))
  if best<0||value>score{best=p;score=value}
 }
 if best<0{return {ok=true,boundary=0x006CEB90}}
 s.loop_restart_thrower=FIXTURE_BASE+u32(best)
 if s.loop_checkpoint==0x006C4316{return {ok=true,boundary=0x006C4316}}
 for which in 0..<2 {
  for slot in 0..<20 {
   p:=PLAYERS+(which*20+slot)*STRIDE;role:=i8(a[p+0x19]);if role<0{continue}
   if role>10||a[p+0x27]>1{return {}}
   grid,valid:=loop_record(a,read_u32(a,0xF56E+int(a[p+0x27]==1)*4),2376);if !valid{return {}}
   at:=(int(role)*2+int(which==side))*108+int(i8(a[0x8EA7]))*12+int(i8(a[0x8EA8]))
   if at<0||at>=len(grid){return {}}
   target:=grid[at];move:=grid_move(a,p,i8(target&15),i8(target>>4));if !move.ok||move.fatal{return {}}
   a[p+0x2B]=0 // actual 007160E0, not the additive 007160D0.
  }
 }
 move:=grid_move(a,best,i8(a[0x8EA7]),i8(a[0x8EA8]));if !move.ok||move.fatal{return {}}
 if !set_carrier(a,best){return {}}
 put_u16(a,best+0x19C,200);put_u16(a,best+0x19A,a[0x8EA7]==0?90:270)
 if s.loop_checkpoint==0x006C68F3||read_u32(a,0xFF320)<2{return {ok=true,boundary=0x006C68F3}}
 return {ok=true}
}
