package match
import g "../geometry"
import n "../numeric"
import r "../random"
import rec "../records"

// 00711D32..00711F38. Selection calls remain explicit boundaries.
loop_dispatch_post_keeper :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];frame:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);pc:=s.model.precision
 distance,valid:=n.sb_f32(read_u32(frame,0x18));if !valid{return {subject=p}}
 if i8(a[0x8EA9])==4&&n.sb_compare(distance,n.sb_int(1))>0 {
  value:=n.sb_mul(n.sb_mul(distance,distance,pc),n.sb_f64(0xC087700000000000),pc)
  put_u32(frame,0x10,read_u32(frame,0x10)+transmute(u32)n.sb_ftol(value))
 }else if x>3&&x<7&&((side==1&&y==0)||(side==0&&y==11)){
  put_u32(frame,0x10,read_u32(frame,0x10)+transmute(u32)(5000-abs(i32(x)-4)*2000))
 }
 if read_u32(frame,0x58)==0&&frame[0x53]==0{put_u32(frame,0x30,read_u32(frame,0x30)-2000)}
 // 006CB930 is the end-third predicate (y<3 / y>8), not the half test.
 half:=g.position_end(u8(side==0),y)
 if half&&i8(a[0x8EA9])!= -1&&a[p+0x106]!=0&&i32(read_u32(frame,0x30))<4000-i32(i16(read_u16(a,0x8ED0))){
  meta,ok:=loop_record(a,read_u32(a,0x4792),80);if !ok{return {subject=p}}
  config:=s.loop_choice_context.model
  allowed,allowed_ok:=rec.decision_fixture_gate({graph=config.external[side],calendar_blocks=s.loop_choice_context.calendar_blocks,calendar_unknown=s.loop_choice_context.calendar_unknown,side=side,fixture_type=meta[0x3A],fixture_byte=meta[0x40],side_state={a[0x1AB],a[0x1AC]},side_flags={read_u32(a,0x9766),read_u32(a,0xB049)}})
  if !allowed_ok{return {subject=p}}
  if allowed{
   if read_u32(a,0xFF324)<111||s.loop_checkpoint==0x006FA490{return {ok=true,subject=p,boundary=0x006FA490}}
   // 00711E3A pushes variant=1, then the current phase, before 006FA490.
   return loop_selection_target(s,table,p,a[0x8EA9],1,0x00711E3F)
  }
 }
 nearest,nearest_ok:=n.sb_f32(read_u32(frame,0x60));if !nearest_ok{return {subject=p}}
 if (g.position_box_target(side,x,y)&&n.sb_compare(nearest,n.sb_f64(0x3FF8000000000000))<=0)||(half&&n.sb_compare(nearest,n.sb_int(1))<0){
  bound:=n.sb_ftol(n.sb_sub(n.sb_int(3000),n.sb_mul(nearest,n.sb_int(1000),pc),pc))
  first,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
  second,second_ok:=r.bounded(&s.model.random,table,transmute(i32)(read_u32(frame,0x30)+2000),pc);if !second_ok{return {subject=p}}
  if second<first&&i8(a[0x8EA9])!= -1&&frame[0x2BC]!=4{
   if s.loop_checkpoint==0x006FA490&&!s.loop_checkpoint_selection{return {ok=true,subject=p,boundary=0x006FA490}}
   return loop_selection_target(s,table,p,a[0x8EA9],0)
  }
 }
 return {ok=true,subject=p}
}
