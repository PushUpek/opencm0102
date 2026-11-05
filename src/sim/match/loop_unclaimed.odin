package match

// 006C9CD0: both source-null command-21 selectors have no eligible candidate.
// The two empty reductions lead directly to 006CB41A. Other domains stop at entry.
loop_unclaimed :: proc(s:^Match_State,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];x,y:=i8(a[0x1C6]),i8(a[0x1C7]);s.loop_unclaimed_args={u32(u8(x)),u32(u8(y))}
 bx,by:=i8(a[0x8EA7]),i8(a[0x8EA8])
 if x<0||x>8||y<0||y>11||bx<0||bx>8||by<0||by>11{return {ok=true,subject=p,boundary=0x006C9CD0}}
 cell:=0x215E+(int(bx)*12+int(by))*90
 for side in 0..<2 {
  count:=int(i8(a[cell+88+side]));if count>11{return {subject=p}}
  for j in 0..<max(0,count){
   q,valid:=link_pointer(a,cell+side*44+j*4,STRIDE);if !valid{return {subject=p}}
   if i8(a[q+0x19])>=0&&i8(a[q+0x2B])<2{return {ok=true,subject=p,boundary=0x006C9CD0}}
  }
 }
 a[0x8EA7]=u8(x);a[0x8EA8]=u8(y);put_u32(a,0xF576,0)
 return {ok=true,subject=p}
}
