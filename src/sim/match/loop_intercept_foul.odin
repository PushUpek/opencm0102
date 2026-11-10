package match
import g "../geometry"
import r "../random"

// 006F605B: the reached low-severity, outfield single-player event.
// Both native disciplinary thresholds reject every signed severity <= 2;
// the original still consumes RNG(15), RNG(5) and the secondary RNG(7).
// Higher severity, the slot announcement and penalty paths stay boundaries.
loop_intercept_foul :: proc(s:^Match_State,table:[]i32,p:int,values:[2]u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27]
 if read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x006F605B}}
 draw,ok:=r.bounded(&s.model.random,table,10,pc);if !ok{return {subject=p}}
 if draw==0{return {ok=true,subject=p,boundary=0x006F6075}}
 applied:=loop_single_foul_low(s,table,p,i8(values[1]));if !applied.ok||applied.boundary!=0{return applied}
 message:=loop_commentary_apply(s,table,p,{0x1FE8,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if i8(values[1])>2{return {ok=true,subject=p,boundary=0x006F6220}}
 _,ok=r.bounded(&s.model.random,table,7,pc);if !ok{return {subject=p}}
 other:=u8(side==0)
 if g.position_box_target(side,i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x006F6387}}
 a[0x8EB2]=6;a[0x8EA7],a[0x8EA8]=a[p+0x102],a[p+0x103];a[0x8EAE]=other
 put_u32(a,0xF582,0)
 best,boundary,valid:=loop_kind7_select_taker(s,other)
 if !valid||boundary!=0{return {ok=valid,subject=p,boundary=boundary}}
 message=loop_commentary_apply(s,table,p,{0x1F79,FIXTURE_BASE,255,u32(other),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if best!=0 {
  y:=i8(a[best+0x103]);advanced:=a[best+0x27]==1&&y<4||a[best+0x27]==0&&y>7
  if advanced {
   x:=i8(a[p+0x102]);code:=x<2||x>6?u32(0x21DF):u32(0x21E0)
   message=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[best+0x2E]),u32(other),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
 }
 if !g.action_post_special(i8(s.loop_intercept_values[3])){return {ok=true,subject=p,boundary=0x006F66D7}}
 return {ok=true,subject=p,accepted=true}
}
