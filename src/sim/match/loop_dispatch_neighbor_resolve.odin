package match
import g "../geometry"
import n "../numeric"

// Actual 007122CB..00712559, both outcomes of the preceding neighbor call.
loop_dispatch_neighbor_resolve :: proc(s:^Match_State,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);wide:=x<2||x>6;attack_end:=(side==1&&y<3)||(side==0&&y>8)
 if f[0x43]==0{
  if !wide||attack_end{put_u32(f,0x14,read_u32(f,0x14)-3000);return {ok=true,subject=p}}
  role:=role_query(a,0,p);wing:=role&0x38!=0&&role&0x880!=0
  add:=i32(-3000)
  if wing{
   attr,ok:=n.sb_f32(read_u32(a,p+0x95));if !ok{return {subject=p}}
   skill:=i32(i8(a[p+0x109]));put_u32(f,0x20,transmute(u32)skill)
   value:=n.sb_mul(n.sb_add(n.sb_int(skill),attr,s.model.precision),n.sb_int(10),s.model.precision)
   legacy:u16
   slot:=i8(a[p+0x19]);if slot>=0&&slot<11{
    words,valid:=loop_record(a,read_u32(a,0x8EC4+int(side)*4),22);if !valid{return {subject=p}}
    legacy=read_u16(words,int(slot)*2)
   }
   if legacy&0x880==0||(side==0&&y<3)||(side==1&&y>8){value=n.sb_sub(value,n.sb_int(250),s.model.precision)}
   add=n.sb_ftol(value)
  }
  put_u32(f,0x14,read_u32(f,0x14)+transmute(u32)add);put_u32(f,0x10,read_u32(f,0x10)-650)
 }else{
  if f[0x2BC]==4{f[0x1F]=u8(clamp(i8(f[0x1F]),i8(3),i8(5)))}
  put_u32(f,0x44,read_u32(f,0x44)-3000)
  if wide&&!attack_end&&!g.position_half(side,y){put_u32(f,0x14,read_u32(f,0x14)+1250);put_u32(f,0x10,read_u32(f,0x10)-500)
  }else if attack_end&&!g.position_box_target(u8(side==0),x,y){
   put_u32(f,0x14,read_u32(f,0x14)+1000);put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)((i32(i8(a[p+0x109]))-20)*100))
  }
 }
 return {ok=true,subject=p}
}
