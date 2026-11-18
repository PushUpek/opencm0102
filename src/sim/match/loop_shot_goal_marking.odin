package match
import r "../random"

// 006D59B0/006D5A10: count/first active opponent whose own registry-based
// marking query points at the scorer. Reuse007160F0, without changing links.
loop_shot_goal_marking :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,value:u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 identities:[]Registry_Identity
 if s.registry_known{identities=s.registry_identities[:]}
 count,first:=0,0
 start:=PLAYERS+int(a[p+0x27]==0)*20*STRIDE
 for i in 0..<20 {
  q:=start+i*STRIDE;if i8(a[q+0x19])<0{continue}
  bits,known:=role_bits_byte(a,0,q);if !known{return {subject=p}}
  if bits&4!=0&&!s.registry_known{return {ok=true,subject=p,boundary=0x007160F0}}
  marked,found,ok:=find_role_player(a,q,0,identities);if !ok{return {subject=p}}
  if found&&marked==p{count+=1;if first==0{first=q}}
 }
 if s.loop_dispatch_frame[0x88]==53||count==0{
  if read_u32(a,0xFF324)<135||s.loop_checkpoint==0x00707840{return {ok=true,subject=p,boundary=0x00707840}}
  return loop_shot_goal_unmarked(s,table,p,shot,value)
 }
 // Local78 is the defender selected at00702478. Argument5 is the
 // caller's old frame+78 low byte, not a sixth boolean argument.
 defender:=s.loop_receive_selected[0]
 if shot.caller_flag!=0&&defender!=0&&defender==FIXTURE_BASE+u32(first)&&i16(read_u16(a,p+0x35))>6750&&i16(read_u16(a,first+0x35))<7250 {
  own_ptr,other_ptr:=read_u32(a,p+0x6D),read_u32(a,first+0x6D)
  if own_ptr!=0&&other_ptr!=0 {
   own,known:=loop_record(a,own_ptr,0x37);other,valid:=loop_record(a,other_ptr,0x37);if !known||!valid{return {subject=p}}
   action:=s.loop_dispatch_frame[0x88]
   if (action==3||action==57)&&i8(own[0x2E])>10&&i32(i8(own[0x2E]))-i32(i8(other[0x2E]))>3 {
    message:=loop_commentary_apply(s,table,p,{0x21C4,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[first+0x2E]),u32(a[first+0x27]),0,1})
    if !message.ok||message.boundary!=0{return message}
   }else{return {ok=true,subject=p,boundary=0x00707727}}
  }
 }
 if shot.caller_flag==0&&defender==0&&count==1&&read_u16(a,first+0x198)!=110&&i16(read_u16(a,first+0x35))<6750&&i16(read_u16(a,p+0x35))>6750&&i8(i16(read_u16(a,0x8ED0))/11)>15 {
  message:=loop_commentary_apply(s,table,p,{0x21C2,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[first+0x2E]),u32(a[first+0x27]),0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 return loop_shot_goal_after_marking(s,table,p,shot,value)
}

//00707CC7: shared value/queued-source suffix after the goal notice arms.
loop_shot_goal_after_marking :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,value:u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 // 0070765A really compares the signed byte+1B with7250, hence cannot
 // emit21C3. The reached keeper-error local is zero.
 if value==14||value==15 {
  code:=value==14?u32(0x2175):u32(0x2176)
  message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }else if value!=1{return {subject=p}}
 draw,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
 if draw!=0&&a[0x475A]!=0&&read_u32(a,0x4761)!=0{return {ok=true,subject=p,boundary=0x00707D1D}}
 if s.loop_checkpoint==0x00707E2B{return {ok=true,subject=p,boundary=0x00707E2B}}
 return loop_shot_goal_extras(s,table,p,shot)
}
