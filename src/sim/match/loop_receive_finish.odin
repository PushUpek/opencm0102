package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Reached phase-4 command-21 reception: transfer possession and finish 006F6C00.
loop_receive_finish :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE);pc:=s.model.precision
 if !set_carrier(a,q){return {subject=p}}
 delta:=i16(u16(v[1]-s.loop_arrival_values[0]-200));put_u16(a,q+0x19C,u16(clamp(delta,-200,200)))
 if i16(read_u16(a,q+0x19C))<100&&i8(a[0x8EA9])!=4&&i8(a[0x8EA9])!= -1{return {ok=true,subject=p,boundary=0x006F91D2}}
 phase:=i8(a[0x8EA9]);if phase> -1&&phase<4{a[0x8EA9]=0}
 y:=i8(a[p+0x103]);goal_y:=max(i8(0),y-3);if a[q+0x27]==0&&a[0x8EA9]!=255{goal_y=min(i8(11),y+3)}
 info,info_ok:=loop_record(a,read_u32(a,q+0x6D),70);if !info_ok{return {subject=p}}
 turn:=g.Action_Carrier_Angle_Input{from={i8(a[p+0x102]),y},to={4,goal_y},info30=i8(info[0x30]),info3b=i8(info[0x3B]),angles=s.model.angles,random=s.model.random,precision=pc};copy(turn.player[:],a[q:q+STRIDE])
 turned,turn_ok:=g.action_carrier_angle(turn,table);if !turn_ok{return {subject=p}};copy(a[q:q+STRIDE],turned.player[:]);s.model.random=turned.random
 minute:=i16(read_u16(a,0x8ED0))/11
 if v[2]!=21{
  if read_u32(a,0xFF324)<110{return {ok=true,subject=p,boundary=0x006F9320}}
  draw,ok:=r.bounded(&s.model.random,table,20,pc);if !ok{return {subject=p}}
  if i8(minute)>i8(u8(draw)+65){return {ok=true,subject=p,boundary=0x006F9437}}
  a[p+0x2B]+=u8(v[4]);s.loop_arrival_args[0]=0;s.loop_arrival_values[4]=0
  put_u16(a,q+0x35,read_u16(a,q+0x35)+200)
  if i8(s.loop_arrival_values[5])==4{return {ok=true,subject=p,boundary=0x006F962D}}
  return loop_receive_contest_reward(s,table,p,q)
 }
 ratio_bits:=u32(0)
 if a[q+7]!=0 {ratio,ok:=n.sb_div(n.sb_int(i32(a[q+8])),n.sb_int(i32(a[q+7])),pc);if !ok{return {subject=p}};stored,valid:=n.action_risk_store(ratio);if !valid{return {subject=p}};ratio_bits=stored}
 s.loop_arrival_args[1]=ratio_bits&255
 draw,draw_ok:=r.bounded(&s.model.random,table,20,pc);if !draw_ok{return {subject=p}}
 if i8(minute)>i8(u8(draw)+55){return {ok=true,subject=p,boundary=0x006F936B}}
 a[p+0x2B]+=u8(v[4]);s.loop_arrival_args[0]=0;s.loop_arrival_values[4]=0
 put_u16(a,q+0x35,read_u16(a,q+0x35)+200)
 if i8(s.loop_arrival_values[5])!=4{return {ok=true,subject=p,boundary=0x006F94E6}}
 a[q+7]+=1;a[q+8]+=1;put_u16(a,q+0x198,0x7B);put_u16(a,q+0x35,read_u16(a,q+0x35)+40)
 put_u16(a,p+0x35,read_u16(a,p+0x35)-10);a[p+7]+=1
 distance,valid:=g.pitch_distance(i8(a[q+0x102]),i8(a[q+0x103]),4,a[q+0x27]==0?i8(0):i8(11));if !valid{return {subject=p}}
 eligible:=true
 if distance>2{var_ok:bool;eligible,var_ok=coarse_relation(a,q);if !var_ok{return {subject=p}}}
 if eligible {
  sx,sy:=i8(a[p+0x102]),i8(a[p+0x103]);end:=a[p+0x27]==0?i8(11):i8(0)
  at_goal:=sy==end&&sx>=3&&sx<=5
  if !at_goal {
   index:=203+(4-int(sx))*24+int(end)-int(sy);if index<0||index>=407{return {subject=p}}
   angle,angle_ok:=g.angle_gate({corridor={match_side=a[0x8EAE],x=sx,y=sy,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=pc},table);if !angle_ok{return {subject=p}};s.model.random=angle.random;eligible=angle.accepted
  }
  if eligible {
   put_u16(a,q+0x35,read_u16(a,q+0x35)+300);a[q+9]+=1
   value,value_ok:=r.bounded(&s.model.random,table,i32(i8(a[q+0x17]))*30+70,pc);if !value_ok{return {subject=p}}
   if value==0{return {ok=true,subject=p,boundary=0x007172D0}}
  }
 }
 if loop_receive_checkpoint(s,0x006F9DAD){return {ok=true,subject=p,boundary=0x006F9DAD}}
 return {ok=true,subject=p}
}

// 006F94E6, successful contest in an ordinary ball phase.
loop_receive_contest_reward :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 a[q+5]+=1
 bonus:=u16(role_query(a,0,q)&6==0?400:200)
 put_u16(a,q+0x35,read_u16(a,q+0x35)+bonus)
 distance,ok:=g.pitch_distance(i8(a[q+0x102]),i8(a[q+0x103]),4,a[q+0x27]==0?i8(0):i8(11))
 if !ok{return {subject=p}}
 if distance>1 {
  eligible,valid:=coarse_relation(a,q);if !valid{return {subject=p}}
  if !eligible{return {ok=true,subject=p}}
 }
 sx,sy:=i8(a[p+0x102]),i8(a[p+0x103])
 end:=a[p+0x27]==0?i8(11):i8(0)
 if sy!=end||sx<3||sx>5 {
  index:=203+(4-int(sx))*24+int(end)-int(sy)
  if index<0||index>=407{return {subject=p}}
  gate,valid:=g.angle_gate({corridor={match_side=a[0x8EAE],x=sx,y=sy,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=s.model.precision},table)
  if !valid{return {subject=p}}
  s.model.random=gate.random
  if !gate.accepted{return {ok=true,subject=p}}
 }
 put_u16(a,q+0x35,read_u16(a,q+0x35)+300)
 a[q+6]+=1
 draw,valid:=r.bounded(&s.model.random,table,i32(i8(a[q+0x17]))*30+70,s.model.precision)
 if !valid{return {subject=p}}
 if draw==0{return {ok=true,subject=p,boundary=0x006F960E}}
 return {ok=true,subject=p}
}
