package match
import g "../geometry"
import r "../random"

// Ordinary pre-clock 006BAC40, one offender, flag=1 and no secondary notice.
// Positions come from the original pending slot, not the player's later cell.
loop_pending_single :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27]
 if read_u32(a,0xFF324)>=117&&read_u32(a,0x4765)!=0&&s.loop_checkpoint==0{return loop_pending_pair(s,table,p)}
 if read_u32(a,0xFF324)<113||a[0x475A]!=1||read_u32(a,0x4765)!=0{return {ok=true,subject=p,boundary=0x006BADA4}}
 applied:=loop_single_foul_low(s,table,p,i8(a[0x475E]));if !applied.ok||applied.boundary!=0{return applied}
 message:=loop_commentary_apply(s,table,p,{0x20FB,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if i8(a[0x475E])>2{return {ok=true,subject=p,boundary=0x006BAE38}}
 _,ok:=r.bounded(&s.model.random,table,7,pc);if !ok{return {subject=p}}
 other:=u8(side==0);x,y:=a[0x475B],a[0x475C]
 penalty:=g.position_box_target(side,i8(x),i8(y))
 code:=u32(0x1F79);a[0x8EB2]=6
 if penalty {code=0x1F7A;a[0x8EB2]=5;put_u32(a,0x478A,0);put_u16(a,p+0x35,read_u16(a,p+0x35)-500)}
 a[0x8EA7],a[0x8EA8]=x,y;a[0x8EAE]=other;put_u32(a,0xF582,0)
 message=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,255,u32(other),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if g.action_post_special(i8(a[0x475F])){return {ok=true,subject=p,boundary=0x006BAFF5}}
 draw,valid:=r.bounded(&s.model.random,table,9,pc);if !valid{return {subject=p}}
 if draw==0 {
  message=loop_commentary_apply(s,table,p,{0x20DF,FIXTURE_BASE,255,u32(side),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
  more,valid:=r.bounded(&s.model.random,table,3,pc);if !valid{return {subject=p}}
  if more==0 {
   message=loop_commentary_apply(s,table,p,{0x20E0,FIXTURE_BASE,255,u32(side),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
  if penalty {
   a[p+0x16]=1
   notice,valid:=r.bounded(&s.model.random,table,7,pc);if !valid{return {subject=p}}
   if notice==0 {
    message=loop_commentary_apply(s,table,p,{0x20D9,FIXTURE_BASE,255,u32(side),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }
  }
 }
 scaled:=loop_foul_scale_team(s,table,p,p,0x3FC00000);if !scaled.ok||scaled.boundary!=0{return scaled}
 clear_commentary_slot(a)
 return {ok=true,subject=p}
}
