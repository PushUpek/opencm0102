package match
import n "../numeric"
import r "../random"

// 006B9BEC..006B9CA1. Empty opposing cells run the actual no-op domain
// of 00716630/006D1210; nonempty cells remain a boundary before event effects.
loop_pre_event :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 for attempt in 0..<20 {
  side,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {}}
  slot,valid:=r.bounded(&s.model.random,table,20,s.model.precision);if !valid{return {}}
  p:=PLAYERS+(int(side)*20+int(slot))*STRIDE
  s.loop_pre_event_player=FIXTURE_BASE+u32(p)
  if i8(a[p+0x19])<0&&attempt<19 {
   energy,good:=n.action_direction_load(read_u32(a,p+0x1A2));if !good{return {subject=p}}
   draw,draw_ok:=r.bounded(&s.model.random,table,110-i32(i8(n.sb_ftol(energy))),s.model.precision);if !draw_ok{return {subject=p}}
   if draw>=1{continue}
  }
  if attempt<19&&i8(a[p+0x19])>=0 {
   x,y:=i8(a[p+0x102]),i8(a[p+0x103]);player_side:=a[p+0x27]
   if player_side>1||x<0||x>=9||y<0||y>=12||a[0x1A3]!=0{return {ok=true,subject=p,boundary=0x006D1210}}
   cell:=0x215E+(int(x)*12+int(y))*90;opposing:=int(player_side==0);count:=int(i8(a[cell+0x58+opposing]))
   if count>11{return {ok=true,subject=p,boundary=0x006D1210}}
   if count>=1 {
    if s.loop_checkpoint==0x006D1210{return {ok=true,subject=p,boundary=0x006D1210}}
    trials:=loop_pre_event_trials(s,table,p,cell,opposing,count);if !trials.ok||trials.boundary!=0{return trials}
   }
  }
  return {ok=true,subject=p}
 }
 return {ok=true}
}
