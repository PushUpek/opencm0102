package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 00712DDA..007130A9, including the reached stronger-skill short-distance bonus.
loop_dispatch_late_random :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 distance,ok:=n.sb_f32(read_u32(f,0x18));if !ok{return {subject=p}}
 if n.sb_compare(distance,n.sb_int(1))>=0{
  noise,valid:=r.bounded(&s.model.random,table,n.sb_ftol(n.sb_mul(distance,n.sb_int(10000),pc)),pc);if !valid{return {subject=p}}
  skill:=i32(i8(a[p+0x109]));fourth:=transmute(i32)(transmute(u32)skill*transmute(u32)skill*transmute(u32)skill*transmute(u32)skill)
  if fourth>noise {
   if s.loop_checkpoint==0x00712E20{return {ok=true,subject=p,boundary=0x00712E20}}
   s.loop_strong_seen=true
   side:=a[p+0x27];x,y:=i8(a[p+0x102]),i8(a[p+0x103])
   if !g.position_box_target(side,x,y)&&n.sb_compare(distance,n.sb_int(2))>=0&&i8(f[0x49])<2&&!(g.position_half(side,y)&&(a[p+0x106]!=0||a[p+0x10B]!=0)){
    if read_u32(a,0xFF324)<36{return {ok=true,subject=p,boundary=0x00712EAF}}
    base,base_ok:=n.sb_f32(read_u32(a,p+0x95));if !base_ok{return {subject=p}}
    mode:=read_u32(a,0xFF324)
    if pc!=.Bits_53{return {ok=true,subject=p,boundary=0x00712EAF}}
    rank:=read_u32(f,0x30);delta:=10000-rank
    bound,represented:=n.dispatch_skill_cube_bound(base,i32(i16(read_u16(a,p+0x29)))*3,transmute(i32)delta,mode>=100,mode>=110)
    if !represented{return {ok=true,subject=p,boundary=0x00712EAF}}
    s.loop_dispatch_rank=transmute(i32)rank
    put_u32(f,0x20,delta)
    value,value_ok:=r.bounded(&s.model.random,table,bound,pc);if !value_ok{return {subject=p}}
    // The RNG argument is still on the stack: [esp+18] aliases frame14.
    put_u32(f,0x14,read_u32(f,0x14)+transmute(u32)value)
    if read_u32(a,0xFF324)<37||s.loop_checkpoint==0x00712EFE{return {ok=true,subject=p,boundary=0x00712EFE}}
   }
   if i8(a[0x8EA9])<4&&i8(f[0x27])<2{
    if s.loop_checkpoint==0x00712F0D{return {ok=true,subject=p,boundary=0x00712F0D}}
    bonus:=n.sb_compare(distance,n.sb_int(5))<0
    if !bonus&&n.sb_compare(distance,n.sb_int(7))<0{draw,good:=r.bounded(&s.model.random,table,500,pc);if !good{return {subject=p}};bonus=draw==0}
    if bonus {
     draw,good:=r.bounded(&s.model.random,table,n.sb_ftol(n.sb_mul(distance,n.sb_int(10),pc)),pc);if !good{return {subject=p}}
     divisor:=max(i32(10),i32(i8(draw)))
     value,valid:=r.bounded(&s.model.random,table,400000/divisor,pc);if !valid{return {subject=p}}
     put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)value)
    }
   }
   put_u32(f,0x44,read_u32(f,0x44)-10000)
   return {ok=true,subject=p}
  }
 }
 side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);if g.position_box_target(side,x,y){return {ok=true,subject=p}}
 attr:=i32(i8(a[p+0x106]));put_u32(f,0x20,transmute(u32)attr)
 first,valid:=r.bounded(&s.model.random,table,attr*30,pc);if !valid{return {subject=p}}
 second,second_ok:=r.bounded(&s.model.random,table,200,pc);if !second_ok{return {subject=p}}
 if first<=second{return {ok=true,subject=p}}
 cell,cell_ok:=grid_cell(a,0,x,y);if !cell_ok{return {subject=p}}
 other:=int(side==0);count:=int(i8(a[cell+0x58+other]));if count>11{return {subject=p}}
 for j in 0..<max(0,count){
  q,q_ok:=link_pointer(a,cell+other*44+j*4,STRIDE);if !q_ok{return {subject=p}}
  if a[q+0x24]==0{continue}
  raw,raw_ok:=n.sb_f32(read_u32(a,p+0x95));if !raw_ok{return {subject=p}}
  number:=i32(i8(a[p+0x17]))*100;put_u32(f,0x20,transmute(u32)number)
  bound:=n.sb_ftol(n.sb_add(n.sb_mul(raw,n.sb_int(125),pc),n.sb_int(number),pc))
  bonus,bonus_ok:=r.bounded(&s.model.random,table,bound,pc);if !bonus_ok{return {subject=p}}
  put_u32(f,0x14,read_u32(f,0x14)+transmute(u32)bonus)
 }
 return {ok=true,subject=p}
}
