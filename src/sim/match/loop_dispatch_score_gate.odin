package match
import n "../numeric"
import g "../geometry"
import r "../random"

loop_dispatch_score_gate :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 s.loop_score_zero=false
 a:=s.fixture.arena[:];field,valid:=n.sb_f32(read_u32(a,p+0xE1));if !valid{return {subject=p}}
 value,ok:=r.bounded(&s.model.random,table,n.sb_ftol(field),s.model.precision);if !ok{return {subject=p}}
 if value==0{
  special:=role_query(a,0,p)&0x40!=0
  if !special{other,other_ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !other_ok{return {subject=p}};special=other==0}
  if special{
   if s.loop_checkpoint==0x0071272C||read_u32(a,0xFF324)==0{return {ok=true,subject=p,boundary=0x0071272C}}
   s.loop_score_zero=true;return loop_dispatch_score_zero(s,table,p)
  }
 }
 return {ok=true,subject=p}
}

loop_dispatch_score_flags :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];if s.loop_dispatch_frame[0x2BC]==4{return {ok=true,subject=p}}
 side:=a[p+0x27];if side>1{return {subject=p}}
 slot:=i32(i8(a[p+0x19]));at:=0xAA6D+int(side)*0x18E3+int(slot)*8
 flags:=u64(read_u32(a,at))|u64(read_u32(a,at+4))<<32
 f:=s.loop_dispatch_frame[:];pc:=s.model.precision;x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 distance,ok:=n.sb_f32(read_u32(f,0x18));if !ok{return {subject=p}}
 if flags&0x02000000!=0&&!g.position_box_target(side,x,y)&&i8(f[0x49])<2&&n.sb_compare(distance,n.sb_int(2))>=0 {
  add:=true
  if read_u16(f,0x70)!=0&&g.position_half(side,y) {
   draw,valid:=r.bounded(&s.model.random,table,i32(i8(a[p+0x106]))*2+20,pc);if !valid{return {subject=p}};put_u32(f,0x20,transmute(u32)draw)
   add=n.sb_compare(n.sb_int(draw),distance)<0
  }
  if add {
   skill:=i32(i8(a[p+0x109]));base:=(400+i32(a[p+0x11])*30+i32(i16(read_u16(a,p+0x29))))*10-transmute(i32)read_u32(f,0x30)
   field95,aok:=n.sb_f32(read_u32(a,p+0x95));fieldE1,bok:=n.sb_f32(read_u32(a,p+0xE1));if !aok||!bok{return {subject=p}}
   value:=n.sb_add(n.sb_int(base),n.sb_mul(n.sb_mul(n.sb_int(skill),field95,pc),fieldE1,pc),pc)
   put_u32(f,0x20,transmute(u32)skill);put_u32(f,0x14,read_u32(f,0x14)+transmute(u32)n.sb_ftol(value))
   if x<2||x>6 {
    first:=role_query(a,0,p);second:=role_query_secondary(a,0,p)
    if first&0x880!=0&&second&0x880!=0&&!g.position_end(side,y) {
     put_u32(f,0x9C,u32(flags))
     if flags&0x400000000!=0{put_u32(f,0x14,read_u32(f,0x14)+500);put_u32(f,0x30,read_u32(f,0x30)-250)}
    }
   }
  }
 }
 if flags&0x08000000!=0&&!g.position_half(side,y) {
  end:=side==0?i8(11):i8(0)
  if !(y==end&&x>=3&&x<=5) {
   index:=203+(4-int(x))*24+int(end)-int(y);if index<0||index>=407{return {subject=p}}
   angle,valid:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=pc},table);if !valid{return {subject=p}}
   s.model.random=angle.random;if !angle.accepted{put_u32(f,0x44,read_u32(f,0x44)+3500)}
  }
 }
 if flags&0x20000000!=0 {
  if s.loop_checkpoint==0x00712C43{return {ok=true,subject=p,boundary=0x00712C43}}
  if n.sb_compare(distance,n.sb_int(2))>=0&&n.sb_compare(distance,n.sb_f64(0x4012000000000000))<0{
   field,valid:=n.sb_f32(read_u32(a,p+0xB1));if !valid{return {subject=p}}
   draw,good:=r.bounded(&s.model.random,table,n.sb_ftol(field),pc);if !good{return {subject=p}}
   bonus:=i32(i16(read_u16(a,p+0x29)))*2+draw*400
   put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)bonus)
  }
 }
 return {ok=true,subject=p}
}

// 0071272C..00712C91. EDI is the literal1000 loaded at00711F50 and
// preserved through the lane/neighbor/random-score calls. No helper answer
// is supplied. The fractional cube uses the same FTOL margin as 00712EAF.
loop_dispatch_score_zero :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if !(g.position_half(side,y)&&(a[p+0x106]!=0||a[p+0x10B]!=0)) {
  base,valid:=n.sb_f32(read_u32(a,p+0x95));if !valid{return {subject=p}}
  if pc!=.Bits_53{return {ok=true,subject=p,boundary=0x00712828}}
  offset:=i32(1000)-i32(g.position_box_target(side,x,y))*1000
  value,represented:=n.dispatch_skill_cube_bound(base,0,offset,false,read_u32(a,0xFF324)>=110)
  if !represented{return {ok=true,subject=p,boundary=0x00712828}}
  put_u32(f,0x20,transmute(u32)offset)
  put_u32(f,0x14,read_u32(f,0x14)+transmute(u32)value)
 }
 if s.loop_checkpoint==0x0071284B{return {ok=true,subject=p,boundary=0x0071284B}}
 distance,valid:=n.sb_f32(read_u32(f,0x18));if !valid{return {subject=p}}
 if n.sb_compare(distance,n.sb_int(2))>=0&&n.sb_compare(distance,n.sb_f64(0x4012000000000000))<0&&x>=2&&x<=6 {
  if a[p+0x109]!=0 {
   attr,ok:=n.sb_f32(read_u32(a,p+0xB1));if !ok{return {subject=p}}
   draw,good:=r.bounded(&s.model.random,table,n.sb_ftol(attr),pc);if !good{return {subject=p}}
   bonus:=i32(i16(read_u16(a,p+0x29)))*2+draw*400+2500
   put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)bonus)
  }
 }else if g.position_box_target(u8(side==0),x,y) {
  skill:=i32(i8(a[p+0x109]));put_u32(f,0x20,transmute(u32)skill)
  attr,ok:=n.sb_f32(read_u32(a,p+0x99));if !ok{return {subject=p}}
  left:=n.sb_sub(n.sb_int(20),n.sb_mul(distance,n.sb_int(4),pc),pc)
  right:=n.sb_add(n.sb_int(skill),attr,pc)
  put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)n.sb_ftol(n.sb_mul(left,right,pc)))
 }
 return {ok=true,subject=p}
}
