package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Original 007137B1..007137DA and 006FA250..006FA287. The five
// caller arguments are carried into the seven-argument acceptance call.
// No captured acceptance result is supplied to the port.
loop_dispatch_action_call :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:]
 action,chosen,moved,tx,ty:=u32(f[0x8C]),read_u32(f,0x58),u32(f[0x54]),u32(f[0x94]),u32(f[0x98])
 if chosen==0{
  // Actual case1 has no selected teammate: command9, then 006FA490.
  put_u16(a,p+0x198,9)
  if read_u32(a,p+0x19E)==0{return {ok=true,subject=p,boundary=0x007139E0}}
  return loop_selection_target(s,table,p,a[0x8EA9],0,0x007137AC)
 }
 s.loop_action_args={action,chosen,moved,tx,ty,0,0}
 put_u16(a,p+0x198,0x6C)
 if loop_action_checkpoint(s,0x007137DA){return {ok=true,subject=p,boundary=0x007137DA}}
 busy:=cleanup_entry_busy(a,p);if !busy.ok{return {subject=p}}
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),action,moved,chosen,tx,ty}
 if loop_action_checkpoint(s,0x006FAD40){return {ok=true,subject=p,boundary=0x006FAD40}}
 return loop_accept_prepare(s,table,p)
}

// Shared real 006FAD40 prefix for both 006FA250 and 006FA490 callers.
loop_accept_prepare :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];tx,ty:=s.loop_action_args[5],s.loop_action_args[6]
 if s.loop_action_observer!=nil {
  s.loop_action_observer(false,FIXTURE_BASE+u32(p),read_u32(a,0xF582),s.loop_action_args,false,{})
 }
 // 006FA250 keeps its incoming lane while 006FAD40 scatters the ball.
 previous_lane:=s.loop_action_parent_lane
 s.loop_action_parent_lane=i8(ty)
 defer {s.loop_action_parent_lane=previous_lane}
 energy,valid:=n.sb_f32(read_u32(a,p+0x4D));if !valid{return {subject=p}}
 value:=i32(10000)-i32(i16(n.sb_ftol(energy)))
 square:=transmute(i32)(transmute(u32)value*transmute(u32)value)
 noise,noise_ok:=r.bounded(&s.model.random,table,square/50000,s.model.precision);if !noise_ok{return {subject=p}}
 distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
 distance:=path_distance(distances[:],i8(a[p+0x102]),i8(a[p+0x103]),i8(tx),i8(ty))
 s.loop_accept_values={transmute(u32)noise,transmute(u32)distance,0xFFFFFFFF,0,0,0,0,0}
 if loop_action_checkpoint(s,0x006FADD2){return {ok=true,subject=p,boundary=0x006FADD2}}
 return loop_accept_score(s,table,p)
}

// 006FADD2..006FAF21: distance penalty, directional threshold and RNG.
loop_accept_score :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];args:=s.loop_action_args;pc:=s.model.precision
 d,valid:=n.sb_f32(s.loop_accept_values[1]);if !valid{return {subject=p}}
 attr,attr_ok:=n.sb_f32(read_u32(a,p+0xC5));if !attr_ok{return {subject=p}}
 if n.sb_compare(attr,n.sb_int(1))<0{attr=n.sb_int(1)}
 penalty:=n.sb_mul(n.sb_mul(n.sb_mul(d,d,pc),d,pc),d,pc)
 penalty,valid=n.sb_div(n.sb_mul(penalty,n.sb_int(4),pc),attr,pc);if !valid{return {subject=p}}
 noise,noise_ok:=r.bounded(&s.model.random,table,n.sb_ftol(penalty),pc);if !noise_ok{return {subject=p}}
 if args[4]==0{value,ok:=r.bounded(&s.model.random,table,i32(i16(noise)),pc);if !ok{return {subject=p}};noise=value}
 action:=u8(args[2])
 if n.sb_compare(d,n.sb_int(2))<0&&action!=0x3D&&action!=0x5C{noise+=n.sb_ftol(n.sb_sub(n.sb_int(250),n.sb_mul(d,n.sb_int(125),pc),pc))}
 phase:=i32(i8(n.sb_ftol(n.sb_add(n.sb_mul(d,n.sb_int(9),pc),n.sb_f64(0x4004000000000000),pc))))/5*5
 phase=max(1,phase)
 side:=a[p+0x27];if side>1{return {subject=p}}
 if action!=0x36&&action!=0x5C&&action!=0x3D{a[0x1A5+int(side)]=1}
 x,y,tx,ty:=i8(args[0]),i8(args[1]),i8(args[5]),i8(args[6])
 index:=int(ty)-int(y)+(int(tx)-int(x))*24;if index< -203||index>203{return {subject=p}}
 argument,arg_ok:=n.action_risk_store(n.sb_add(d,n.sb_int(1),pc));if !arg_ok{return {subject=p}}
 aux,aux_ok:=loop_record(a,read_u32(a,p+0x6D),70);if !aux_ok{return {subject=p}}
 direction,dir_ok:=g.action_direction({action=i16(i8(action)),source_x=x,source_y=y,target_x=tx,target_y=ty,current_angle=i16(read_u16(a,p+0x19A)),match_angle=i16(read_u16(a,0x8ED8)),table_angle=s.model.angles[index+203],argument=argument,field=read_u32(a,p+0xE5),state=a[p+0x2C],attribute_30=i8(aux[0x30]),attribute_3b=i8(aux[0x3B]),precision=pc});if !dir_ok{return {subject=p}}
 turn_noise,turn_ok:=r.bounded(&s.model.random,table,i32(direction.output),pc);if !turn_ok{return {subject=p}}
 s.loop_accept_values[3]=transmute(u32)noise;s.loop_accept_values[4]=u32(u8(phase));s.loop_accept_values[5]=transmute(u32)turn_noise;s.loop_accept_values[6]=u32(u16(i16(i8(action))))
 if loop_action_checkpoint(s,0x006FAF21){return {ok=true,subject=p,boundary=0x006FAF21}}
 return loop_accept_rank(s,table,p)
}

// Reached default table entries (including command11), then common ranking.
// Other action groups and state-five modifiers remain explicit boundaries.
loop_accept_rank :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];action:=s.loop_action_args[2]
 wide_pass:=action==8&&read_u32(a,0xFF324)>=110
 lateral:=action==93&&read_u32(a,0xFF324)>=110
 goal_kick:=action==90&&read_u32(a,0xFF324)>=110
 corner:=action==52&&read_u32(a,0xFF324)>=110
 cross:=action==94&&read_u32(a,0xFF324)>=110
 if action!=55 && action!=0x3C && action!=0x1F&&action!=0x3D&&action!=7&&!wide_pass&&!lateral&&!goal_kick&&!corner&&!cross&&action!=9&&action!=11&&action!=92&&action!=91&&action!=62&&action!=54{return {ok=true,subject=p,boundary=0x006FAF21}}
 if action==55&&read_u32(a,0xFF324)<53{return {ok=true,subject=p,boundary=0x006FAF21}}
 skill_at:=lateral?0x130:0x11A+int(action)*2
 base:=u16(read_u16(a,p+skill_at)-u16(s.loop_accept_values[5]))
 rank:=transmute(i32)(u32(base)-s.loop_accept_values[3])
 // Table slot5 (commands91/92): BP uses p194 minus the distance noise only.
 if action==91||action==92{rank=i32(u16(read_u16(a,p+0x194)-u16(s.loop_accept_values[3])))}
 if action==55||corner{rank=i32(u16(read_u16(a,p+0x182)-u16(i32(i16(s.loop_accept_values[3]))/5)))+300}
 if goal_kick{rank=i32(u16(read_u16(a,p+0x156)-u16(s.loop_accept_values[3])+300))}
 if action==54{rank=i32(u16(read_u16(a,p+0x186)-u16(s.loop_accept_values[3]*2)))}
 // Table slot7 (command94) uses p12A even though its opcode is 0x5E.
 end_rank:=false
 if cross{
  y:=i8(a[p+0x103]);side:=a[p+0x27];role:=role_query(a,0,p)
  if (y==0||y==11)&&role&0x880!=0&&role_query_secondary(a,0,p)&0x880!=0{
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006FAF8D{return {ok=true,subject=p,boundary=0x006FAF8D}}
   step:Loop_Off_Ball;rank,step=loop_accept_end_rank(s,p);if !step.ok||step.boundary!=0{return step};end_rank=true
  }
  skill:=read_u16(a,p+0x12A)
  if !end_rank {
  if y==0||y==11||(((side==1&&y<3)||(side==0&&y>8))&&role&0x880!=0){rank=i32(u16(skill-u16(s.loop_accept_values[5])))+25
  }else{rank=transmute(i32)(u32(u16(skill-u16(i32(i16(s.loop_accept_values[3]))/3)))-s.loop_accept_values[5])}
  }
 }
 if action==7||wide_pass{
  y:=i8(a[p+0x103]);role:=role_query(a,0,p)
  if (y==0||y==11)&&role&0x880!=0{
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006FAF59{return {ok=true,subject=p,boundary=0x006FAF59}}
   if role_query_secondary(a,0,p)&0x880!=0{
    step:Loop_Off_Ball;rank,step=loop_accept_end_rank(s,p);if !step.ok||step.boundary!=0{return step};end_rank=true
   }
  }
  if !end_rank {
  if y==0||y==11||(((a[p+0x27]==1&&y<3)||(a[p+0x27]==0&&y>8))&&role&0x880!=0){
   rank=i32(u16(base+25))
  }else{
   skill:=read_u16(a,p+0x11A+int(action)*2)
   rank=transmute(i32)(u32(u16(skill-u16(i32(i16(s.loop_accept_values[3]))/3)))-s.loop_accept_values[5])
  }
  }
 }
 if i8(a[0x8EA9])==5{return {ok=true,subject=p,boundary=0x006FB3C5}}
 first,ok:=r.bounded(&s.model.random,table,i32(i16(s.loop_accept_values[0])),s.model.precision);if !ok{return {subject=p}}
 second,valid:=r.bounded(&s.model.random,table,i32(i16(rank)),s.model.precision);if !valid{return {subject=p}}
 low:=u16(read_u16(a,p+0x19C)-u16(first))
 score:=u32(low)+transmute(u32)second
 score=(score&0xFFFF0000)|u32(u16(score)+read_u16(a,p+0x29))
 s.loop_accept_values[7]=score
 if loop_action_checkpoint(s,0x006FB4BC){return {ok=true,subject=p,boundary=0x006FB4BC}}
 if action==55&&read_u32(a,0xFF324)<54{return {ok=true,subject=p,boundary=0x006FB4BC}}
 if i8(a[0x8EA9])==4||action==54||action==55||goal_kick||corner{s.loop_selector_values={};return loop_action_risk(s,table,p)}
 if loop_action_checkpoint(s,0x006FB4D2){return {ok=true,subject=p,boundary=0x006FB4D2}}
 return loop_action_selector(s,table,p)
}
