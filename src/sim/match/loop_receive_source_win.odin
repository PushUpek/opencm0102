package match
import n "../numeric"
import g "../geometry"
import r "../random"

// Reached006F979B recovery with a real selected opponent and saved phase4.
// The result is computed from raw participant metadata; messages share9934.
loop_receive_source_win :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE);pc:=s.model.precision
 if q<PLAYERS||q+STRIDE>len(a)||i8(s.loop_arrival_values[5])!=4{return {ok=true,subject=p,boundary=0x006F979B}}
 if !set_carrier(a,p){return {subject=p}}
 put_u16(a,p+0x35,read_u16(a,p+0x35)+4);put_u16(a,p+0x198,u16(s.loop_arrival_values[3]))
 amount:=n.sb_ftol(n.sb_mul(n.sb_int(i32(i16(s.loop_arrival_values[0]))),n.sb_f64(0xBFC745D1745D1746),pc))
 put_u32(a,0x4782,read_u32(a,0x4782)-transmute(u32)amount);put_u32(a,0x4786,read_u32(a,0x4786)-transmute(u32)amount)
 a[q+0x2B]+=u8(v[5])
 first,second:=read_u32(a,p+0x6D),read_u32(a,q+0x6D);code:=u32(0)
 if first!=0&&second!=0 {
  source,source_ok:=loop_record(a,first,70);target,target_ok:=loop_record(a,second,70);if !source_ok||!target_ok{return {subject=p}}
  draw,ok:=r.bounded(&s.model.random,table,3,pc);if !ok{return {subject=p}}
  if i32(i8(source[0x2E]))+draw+3<i32(i8(target[0x2E])){code=0x2164}
  if code==0&&role_query(a,0,q)!=1{
   draw,ok:=r.bounded(&s.model.random,table,3,pc);if !ok{return {subject=p}}
   if i32(i8(source[0x2E]))>i32(i8(target[0x2E]))+draw+5{code=0x21CB}
  }
 }
 if code==0&&role_query(a,0,q)==1{
  draw,ok:=r.bounded(&s.model.random,table,5,pc);if !ok{return {subject=p}}
  if draw!=0{code=0x214F}
 }
 if code==0{code=0x1F5D}
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1}
 if read_u32(a,0xFF324)<22||s.loop_checkpoint==0x006F9934{return {ok=true,subject=p,boundary=0x006F9934}}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 return loop_receive_source_win_finish(s,table,p,q)
}

// Saved phase4 suffix after9934. The source keeps possession and the selected
// opponent receives the failure penalty, unlike the opposite-winner adapter.
loop_receive_source_win_finish :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 put_u16(a,p+0x198,0x7B);a[q+7]+=1
 penalty:=u16(10);if role_query(a,0,q)==1{penalty=600};put_u16(a,q+0x35,read_u16(a,q+0x35)-penalty)
 put_u16(a,p+0x35,read_u16(a,p+0x35)+40);a[p+7]+=1;a[p+8]+=1
 distance,dist_ok:=g.pitch_distance(i8(a[q+0x102]),i8(a[q+0x103]),4,a[q+0x27]==0?i8(0):i8(11));if !dist_ok{return {subject=p}}
 eligible:=true
 if distance>1{ok:bool;eligible,ok=coarse_relation(a,q);if !ok{return {subject=p}}}
 if eligible {
  x,y:=i8(a[p+0x102]),i8(a[p+0x103]);end:=a[p+0x27]==0?i8(11):i8(0)
  if !(y==end&&x>=3&&x<=5){
   index:=203+(4-int(x))*24+int(end)-int(y);if index<0||index>=407{return {subject=p}}
   angle,ok:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=pc},table);if !ok{return {subject=p}};s.model.random=angle.random;eligible=angle.accepted
  }
  if eligible{
   put_u16(a,p+0x35,read_u16(a,p+0x35)+300);a[p+9]+=1
   draw,ok:=r.bounded(&s.model.random,table,i32(i8(a[q+0x17]))*30+70,pc);if !ok{return {subject=p}}
   if draw==0{return {ok=true,subject=p,boundary=0x007172D0}}
  }
 }
 delta:=i16(read_u16(a,p+0x19C)+u16(s.loop_arrival_values[0])-u16(s.loop_receive_selected[1])-200)
 put_u16(a,p+0x19C,u16(clamp(delta,-200,200)))
 reaction:=loop_parent_nested_off_ball(s,table,p);if !reaction.ok||reaction.boundary!=0{return reaction}
 return loop_receive_recovery_tail(s,table,p)
}
