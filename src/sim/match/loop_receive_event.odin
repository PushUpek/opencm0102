package match
import g "../geometry"
import r "../random"
import n "../numeric"

Loop_Event_Result :: struct {ok,event:bool,values:[2]u8}

// Complete raw-state adapter for 006CFCA0 -> 006E9540, shared by real callers.
loop_event :: proc(s:^Match_State,table:[]i32,p:int,command:i16)->Loop_Event_Result {
 a:=s.fixture.arena[:];pc:=s.model.precision;out:Loop_Event_Result
 blocked,valid:=commentary_gate(a);if !valid{return {}}
 own_box:=g.position_box_target(a[p+0x27],i8(a[p+0x102]),i8(a[p+0x103]))
 if !blocked&&!(role_query(a,0,p)&1!=0&&own_box) {
  allow:=true;other:=read_u32(a,0xF5B6)
  if other!=0 {
   record,ok:=loop_record(a,other,0x29);if !ok{return {}}
   draw,good:=r.bounded(&s.model.random,table,i32(i8(record[0x28]))+15,pc);if !good{return {}}
   if draw==0{put_u16(a,0xF5BA,read_u16(a,0xF5BA)-250);allow=false}
  }
  if allow&&own_box{draw,ok:=r.bounded(&s.model.random,table,4,pc);if !ok{return {}};allow=draw==0}
  if allow {
   put_u16(a,0xF5BA,read_u16(a,0xF5BA)+175)
   draw,ok:=r.bounded(&s.model.random,table,command==0x25?i32(20):i32(155),pc);if !ok{return {}}
   selected:=command==0x25?draw!=0:(draw==0&&i8(a[0x8EA9])>=2)
   if selected {
    value,good:=r.bounded(&s.model.random,table,i32(a[p+0x14]),pc);if !good{return {}}
    out.event=true;out.values={4,u8(value)+1}
   }
  }
 }
 out.ok=true;return out
}

loop_receive_event :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 event:=loop_event(s,table,p,i16(i8(s.loop_arrival_values[6])));if !event.ok{return {subject=p}}
 s.loop_receive_event=event.event;if event.event{s.loop_receive_event_values=event.values}
 if loop_receive_checkpoint(s,0x006F724E){return {ok=true,subject=p,boundary=0x006F724E}}
 if s.loop_receive_event{
  if read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x006F7256}}
  // 006F7256: a zero announcement draw records the pending slot and
  // continues normal selection. The nonzero foul branch is still separate.
  distance,known:=n.sb_f32(s.loop_arrival_values[1]);if !known{return {subject=p}}
  bound:=n.sb_ftol(n.sb_add(n.sb_mul(distance,n.sb_int(5),s.model.precision),n.sb_int(2),s.model.precision))
  draw,ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !ok{return {subject=p}}
  if draw!=0{
   if loop_receive_checkpoint(s,0x006F7347){return {ok=true,subject=p,boundary=0x006F7347}}
   return loop_receive_single_foul(s,table,p,event.values)
  }
  _=commentary_slot_write(a,u16(s.loop_arrival_values[6]),FIXTURE_BASE+u32(p),0,0,1,a[p+0x102],a[p+0x103],event.values[0],event.values[1])
 }
 put_u32(a,0xF582,FIXTURE_BASE+u32(p))
 return loop_receive_selector(s,table,p)
}

//006F7347..006F8CEA: the reached single-offender, low-severity event.
//006CFD10 wraps006E9630; its Boolean flag is1, while values[0] is kind4.
loop_receive_single_foul :: proc(s:^Match_State,table:[]i32,p:int,values:[2]u8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];side:=a[p+0x27];pc:=s.model.precision
 applied:=loop_single_foul_low(s,table,p,i8(values[1]));if !applied.ok||applied.boundary!=0{return applied}
 message:=loop_commentary_apply(s,table,p,{0x1FE8,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if i8(values[1])>2{return {ok=true,subject=p,boundary=0x006F739A}}
 _,ok:=r.bounded(&s.model.random,table,7,pc);if !ok{return {subject=p}}
 if g.position_box_target(side,i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x006F7539}}
 other:=u8(side==0)
 a[0x8EB2]=6;a[0x8EA7],a[0x8EA8]=a[p+0x102],a[p+0x103];a[0x8EAE]=other;put_u32(a,0xF582,0)
 best,boundary,valid:=loop_kind7_select_taker(s,other);if !valid||boundary!=0{return {ok=valid,subject=p,boundary=boundary}}
 message=loop_commentary_apply(s,table,p,{0x1F79,FIXTURE_BASE,255,u32(other),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if best!=0{
  y:=i8(a[best+0x103]);advanced:=a[best+0x27]==1&&y<4||a[best+0x27]==0&&y>7
  if advanced{
   x:=i8(a[p+0x102]);code:=x<2||x>6?u32(0x21DF):u32(0x21E0)
   message=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[best+0x2E]),u32(other),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
 }
 if !g.action_post_special(i8(s.loop_arrival_values[6])){
  if read_u32(a,0xFF324)<127{return {ok=true,subject=p,boundary=0x006F788D}}
  //006F788D..006F794C. The supported006E9630 path leaves flag1
  // and its initialized binary32 factor1.5 unchanged. Thus the later
  // flag3..6/penalty20D9 branch is not taken for this caller.
  draw,draw_ok:=r.bounded(&s.model.random,table,9,pc);if !draw_ok{return {subject=p}}
  if draw==0{
   message=loop_commentary_apply(s,table,p,{0x20DF,FIXTURE_BASE,255,u32(side),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
   follow,known:=r.bounded(&s.model.random,table,3,pc);if !known{return {subject=p}}
   if follow==0{
    message=loop_commentary_apply(s,table,p,{0x20E0,FIXTURE_BASE,255,u32(side),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }
  }
  scaled:=loop_foul_scale_team(s,table,p,p,0x3FC00000)
  if !scaled.ok||scaled.boundary!=0{return scaled}
 }
 put_u16(a,p+0x35,read_u16(a,p+0x35)-25)
 return {ok=true,subject=p}
}
