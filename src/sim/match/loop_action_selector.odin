package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Actual nine-argument 006FB4F4 call and 006C87E0 initialization.
// Output addresses are caller-frame offsets, not captured helper answers.
loop_action_selector :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];source:=FIXTURE_BASE+u32(p)
 if read_u32(a,0xFF324)>=110&&s.loop_checkpoint==0{return loop_receive_selector(s,table,p,accepting=true)}
 initial,ok:=g.action_target_initialize({x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),source_present=true,source_token=source,source_side=a[p+0x27],caches={read_u32(a,0xF59E),read_u32(a,0xF5A2)},precision=s.model.precision});if !ok{return {subject=p}}
 if initial.early_return{
  if read_u32(a,0xFF324)>=42&&s.loop_action_args[2]==62{s.loop_selector_values={};return loop_action_risk(s,table,p)}
  return {ok=true,subject=p,boundary=0x006C8850}
 }
 s.loop_selector_values={source,u32(a[p+0x27]),0x6C,0x3A,0x4F,0x40,0x28,0x58,0,u32(initial.side),initial.distance,0,FIXTURE_BASE+u32(initial.bucket_offset),0,0,0,0,0,0,0,0,0,0,0}
 if loop_action_checkpoint(s,0x006C8924){return {ok=true,subject=p,boundary=0x006C8924}}
 bucket:=int(initial.bucket_offset);side:=int(initial.side);count:=int(i8(a[bucket+0x58+side]));if count>11{return {subject=p}}
 for j in 0..<max(0,count){
  token:=read_u32(a,bucket+side*44+j*4);if token<FIXTURE_BASE+PLAYERS||(token-FIXTURE_BASE-PLAYERS)%STRIDE!=0||(token-FIXTURE_BASE-PLAYERS)/STRIDE>=40{return {subject=p}}
  q:=int(token-FIXTURE_BASE);if i8(a[q+0x19])<0||i8(a[q+0x2B])>=2{continue}
  src,candidate:[446]u8;copy(src[:],a[p:p+STRIDE]);copy(candidate[:],a[q:q+STRIDE])
  flag_at:=0xAA6D+int(a[q+0x27])*0x18E3+int(i8(a[q+0x19]))*8
  factor,valid:=g.action_target_factor({source=src,candidate=candidate,source_token=source,x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),flags=read_u32(a,flag_at),team_flags=read_u32(a,0x9766+side*0x18E3),tactic=role_query(a,0,q),match_byte=a[0x1AB+side],random=s.model.random,precision=s.model.precision},table);if !valid{return {subject=p}}
  s.model.random=factor.random;s.loop_selector_values[14]=factor.factor;s.loop_selector_values[15]=token
  if loop_action_checkpoint(s,0x006C8B3C){return {ok=true,subject=p,boundary=0x006C8B3C}}
  gated:=loop_selector_gate(s,table,p,q);if !gated.ok||gated.boundary!=0{return gated}
 }
 s.loop_selector_values={}
 if loop_action_checkpoint(s,0x006FB4F9){return {ok=true,subject=p,boundary=0x006FB4F9}}
 return loop_action_risk(s,table,p)
}

// Original command-0x6C admission (006C9071..006C913A). Its base is
// 10/500/1000 plus a goal-box correction, unlike the kind16 gate.
loop_selector_gate :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];v:=s.loop_selector_values[:];pc:=s.model.precision
 base:=i32(1000);if role_query(a,0,p)==1{base=10}else if read_u16(a,q+0x198)&0x100!=0{base=500}
 side:=u8(v[9]);x,y:=i8(a[0x8EA7]),i8(a[0x8EA8])
 if x>=2&&x<=6&&((side==1&&y>=10&&y<=11)||(side!=1&&y>=0&&y<=1)){base+=1300}
 attr,ok:=n.sb_f32(read_u32(a,q+0x75));if !ok{return {subject=p}}
 threshold:=n.sb_add(n.sb_mul(n.sb_sub(n.sb_f64(0x4025000000000000),n.action_target_reload(v[10]),pc),attr,pc),n.sb_int(i32(i8(a[q+0x10D]))+i32(i8(a[q+0x10A]))),pc)
 raw:=n.action_direction_double_bits(threshold)
 bound,valid:=n.sb_div(n.sb_int(base),n.action_target_reload(v[14]),pc);if !valid{return {subject=p}}
 draw,draw_ok:=r.bounded(&s.model.random,table,n.sb_ftol(bound),pc);if !draw_ok{return {subject=p}}
 v[16]=u32(raw);v[17]=u32(raw>>32);v[18]=transmute(u32)draw
 if loop_action_checkpoint(s,0x006C913A){return {ok=true,subject=p,boundary=0x006C913A}}
 if n.sb_compare(n.sb_int(draw),n.sb_f64(raw))<0&&i8(a[0x8EA9])<4{return {ok=true,subject=p,boundary=0x006C915A}}
 return {ok=true,subject=p}
}

// The actual 006FB512 call uses the NULL selector result and flag zero.
loop_action_risk :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 s.loop_severity_args={FIXTURE_BASE+u32(p),0x6C,0,0,0}
 severity,ok:=g.action_severity_prefix(s.model.random,table,s.model.precision);if !ok{return {subject=p}}
 s.loop_severity=severity;s.model.random=severity.random
 represented,valid:=loop_first_risk(s,table,p);if !valid{return {subject=p}}
 if !represented{return {ok=true,subject=p,boundary=0x006CFEBB}}
 if loop_action_checkpoint(s,0x006CFFBE){return {ok=true,subject=p,boundary=0x006CFFBE}}
 return loop_action_risk_return(s,table,p)
}

// Post-risk parent loop with second=NULL, command0x6C and flag0.
// Execute registration/effects when the held registry is available.
loop_action_risk_return :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 events:=loop_post_risk_events(s,table,p,0x6C)
 if !events.ok||events.boundary!=0{return events}
 if loop_action_checkpoint(s,0x006FB517){return {ok=true,subject=p,boundary=0x006FB517}}
 return loop_action_effects(s,table,p)
}

// NULL-target continuation 006FB517 -> 006FC98B..006FCB11.
// Conditional commentary and a missing refresh context remain boundaries.
loop_action_effects :: proc(s:^Match_State,table:[]i32,p:int,defender_score:i16=0)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);box:=x>=2&&x<=6&&((side==0&&y>=10&&y<=11)||(side==1&&y>=0&&y<=1))
 if !box{
  draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x31))),pc);if !ok{return {subject=p}}
  if draw< -10{
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006FC9E4{return {ok=true,subject=p,boundary=0x006FC9E4}}
   staff,known:=loop_record(a,read_u32(a,p+0x69),110);if !known{return {subject=p}}
   reserve,valid:=n.carrier_advantage_reserve(read_u32(a,p+0x1A2),i8(staff[0x5D]),pc);if !valid{return {subject=p}}
   put_u32(a,p+0x1A2,reserve)
   message:=loop_commentary_apply(s,table,p,{0x211D,FIXTURE_BASE,255,u32(side==0),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
   trial,good:=r.bounded(&s.model.random,table,10+i32(i8(staff[0x5A]))*20,pc);if !good{return {subject=p}}
   if trial==0{
    change,drawn:=r.bounded(&s.model.random,table,3,pc);if !drawn{return {subject=p}}
    changed,valid_change:=loop_attribute17(s,table,p,-i8(change));if !valid_change{return {subject=p}}
    if changed&&!loop_refresh_player(s,table,p,false){return {ok=true,subject=p,boundary=0x006EECB0}}
   }
  }
 }
 put_u32(a,0xF576,FIXTURE_BASE+u32(p));put_u16(a,0x8D4A,u16(s.loop_accept_values[6]));a[p+1]+=1
 staff,valid:=loop_record(a,read_u32(a,p+0x69),110);if !valid{return {subject=p}}
 draw,ok:=r.bounded(&s.model.random,table,10+i32(i8(staff[0x5A]))*20,pc);if !ok{return {subject=p}}
 if draw==0{
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006FCAEB{return {ok=true,subject=p,boundary=0x006FCAEB}}
  change,valid:=r.bounded(&s.model.random,table,3,pc);if !valid{return {subject=p}}
  changed,known:=loop_attribute17(s,table,p,-i8(change));if !known{return {subject=p}}
  if changed&&(s.loop_checkpoint==0x006EECB0||!loop_refresh_player(s,table,p,false)){return {ok=true,subject=p,boundary=0x006EECB0}}
 }
 if loop_action_checkpoint(s,0x006FCB11){return {ok=true,subject=p,boundary=0x006FCB11}}
 return loop_action_correction(s,table,p,defender_score)
}

// 006FCB11..006FCC27. Carrier release, score delta and stored weather factor.
loop_action_correction :: proc(s:^Match_State,table:[]i32,p:int,defender_score:i16=0)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision
 if read_u32(a,0xF582)!=0{
  s.loop_action_previous_state=i32(i8(a[0x1A7]))
  put_u32(a,0x4786,0);a[0x8EAE]=255;put_u32(a,0xF582,0);a[0x1A7]=0;put_u16(a,p+0x29,0);put_u16(a,p+0x19C,0)
 }
 score:=i32(i16(s.loop_accept_values[7]))-i32(defender_score)
 put_u16(a,0x8ED6,u16(score));a[0x8EB9]=u8(s.loop_action_args[0]);a[0x8EA6]=u8(s.loop_action_args[1])
 value:=n.sb_add(n.sb_mul(n.sb_int(i32(i8(a[0x8EA9]))),n.sb_f64(0x3FD3333333333333),pc),n.sb_int(1),pc)
 raw,ok:=n.action_risk_store(value);if !ok{return {subject=p}}
 weather:=i32(i8(a[0x4756]))-1
 if weather>=0&&weather<4{
  coefficients:=[4]u32{0x3F99999A,0x3FB33333,0x3FCCCCCD,0x3FE66666}
  coefficient,valid:=n.sb_f32(coefficients[weather]);if !valid{return {subject=p}}
  raw,ok=n.action_risk_store(n.sb_mul(n.action_target_reload(raw),coefficient,pc));if !ok{return {subject=p}}
 }
 stored:=n.action_target_reload(raw)
 bound:=n.sb_ftol(n.sb_mul(n.sb_mul(stored,stored,pc),n.sb_int(10),pc))
 draw,valid:=r.bounded(&s.model.random,table,bound,pc);if !valid{return {subject=p}}
 // 006FCC0C stores ebx (the pre-defender score, loop_accept_values[7]) into [esp+0x1c]
 // before subtracting defender_score at 006FCC20 for the scatter comparison.
 stored_quality:=read_u32(a,0xFF324)>=157?i32(i16(s.loop_accept_values[7])):score
 s.loop_accept_values[0]=transmute(u32)stored_quality;s.loop_accept_values[3]=raw;s.loop_accept_values[6]=u32(i32(i8(a[0x8EA9])))
 s.loop_action_comparison=score-draw
 if loop_action_checkpoint(s,0x006FCC27){return {ok=true,subject=p,boundary=0x006FCC27}}
 return loop_action_cost(s,table,p)
}

// Reached no-position-noise branch through the literal player+35 decrement.
loop_action_cost :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 if s.loop_action_comparison<0{scatter:=loop_action_scatter(s,table,p);if !scatter.ok||scatter.boundary!=0{return scatter}}
 a:=s.fixture.arena[:];args:=s.loop_action_args;cost:=u16(36)
 if args[4]!=0{
  // 006FCDB5: a moving target in the end third uses the small fixed cost.
  if args[3]!=0&&own_third(i8(a[p+0x27]),i8(args[6])){
   cost=role_query(a,0,p)==1?u16(13):u16(20)
  }else{
   cost=0
   if role_query(a,0,p)==1{cost=66}else{
    side:=a[p+0x27];from,to:=i8(args[1]),i8(args[6])
    if (side==1&&from>=6&&to>=6)||(side==0&&from<6&&to<6){cost=100}
   }
   action:=u8(args[2]);if action==6||action==7||action==8{cost+=20}else{cost+=72}
  }
 }
 put_u16(a,p+0x35,read_u16(a,p+0x35)-cost)
 if loop_action_checkpoint(s,0x006FCE73){return {ok=true,subject=p,boundary=0x006FCE73}}
 return loop_action_special_gate(s,table,p)
}

// 006FCC2D..006FCDA1: ordered target perturbation from raw distance/weather.
loop_action_scatter :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=s.loop_action_args;pc:=s.model.precision
 distance,ok:=n.sb_f32(s.loop_accept_values[1]);weather,weather_ok:=n.sb_f32(s.loop_accept_values[3]);if !ok||!weather_ok{return {subject=p}}
 bound:=i32(i8(n.sb_ftol(n.sb_mul(n.sb_add(n.sb_mul(weather,distance,pc),n.sb_int(1),pc),n.sb_f64(0x3FE0000000000000),pc))))
 // EBP carries this signed-byte bound until classification reuses it.
 s.loop_selector_values[0]=u32(u8(bound))
 first,first_ok:=r.bounded(&s.model.random,table,bound,pc);if !first_ok{return {subject=p}}
 second,second_ok:=r.bounded(&s.model.random,table,bound,pc);if !second_ok{return {subject=p}}
 x:=i8(u8(args[5])-u8(first)+u8(second));y:=i8(args[6]);role:=role_query(a,0,p);preserve:=false
 if role==1 {
  draw,valid:=r.bounded(&s.model.random,table,(i32(i16(read_u16(a,p+0x29)))+400)*50,pc);if !valid{return {subject=p}};preserve=draw!=0
 }
 if !preserve {
  third,third_ok:=r.bounded(&s.model.random,table,bound,pc);if !third_ok{return {subject=p}}
  fourth,fourth_ok:=r.bounded(&s.model.random,table,bound,pc);if !fourth_ok{return {subject=p}}
  y=i8(u8(args[6])-u8(third)+u8(fourth))
 }
 // 006FCC6B/006FCCCF reuse the phase/weather stack slots for target bytes.
 s.loop_accept_values[6]=(s.loop_accept_values[6]&0xFFFFFF00)|u32(u8(x))
 s.loop_accept_values[3]=(s.loop_accept_values[3]&0xFFFFFF00)|u32(u8(y))
 s.loop_action_flags=u8(x) // EBX, before classification assigns actual flags.
 if x!=i8(args[5])||y!=i8(args[6]) {
  if args[4]!=0 {
   cost:=u16(0)
   if role==1{cost=50}else if g.position_half(a[p+0x27],i8(args[1]))&&g.position_half(a[p+0x27],y){cost=110}
   action:=u8(args[2]);cost+=action==6||action==7||action==8||action==0x5E?u16(15):u16(100)
   put_u16(a,p+0x35,read_u16(a,p+0x35)-cost)
  }
  s.loop_action_args[5]=u32(u8(x));s.loop_action_args[6]=u32(u8(y))
  distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
  s.loop_accept_values[1]=transmute(u32)path_distance(distances[:],i8(args[0]),i8(args[1]),x,y)
 }
 s.loop_action_comparison=0
 return {ok=true,subject=p}
}

// 006FCE73..006FD2A6, with the rare additional calculation kept explicit.
loop_action_special_gate :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];state:=read_u16(a,p+0x198);action:=u8(s.loop_action_args[2])
 if action==8{
  if read_u32(a,0xFF324)<110{return {ok=true,subject=p,boundary=0x006FD5BF}}
  return loop_action_classify(s,table,p)
 }
 skip:=state>=0xF&&state<=0x12||action==6||action==7||action==0x5E||action==52||action==54||action==55||action==90
 if !skip{
  draw,ok:=r.bounded(&s.model.random,table,20,s.model.precision);if !ok{return {subject=p}}
  if i32(i8(u8(s.loop_accept_values[4])))>=30-draw&&i8(a[0x8EA9])<3&&role_query(a,0,p)!=1{
   roll,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
   if roll==0{
    if loop_action_checkpoint(s,0x006FCF2C){return {ok=true,subject=p,boundary=0x006FCF2C}}
    return loop_action_rare(s,table,p)
   }
  }
 }
 if loop_action_checkpoint(s,0x006FD2A6){return {ok=true,subject=p,boundary=0x006FD2A6}}
 return loop_action_classify(s,table,p)
}

// 006FCF2C: evaluate the phase and select the rare positional message.
loop_action_rare :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 goal_box:=g.position_box_target(u8(side==0),x,y)
 recovery:=x>=2&&x<=6&&((side==1&&y>7)||(side==0&&y<4))
 // Reached006FD24F: abs(x-4)>=2 and central lane emits no extra message.
 middle:=read_u32(a,0xFF324)>=55&&side==0&&x==2&&y==5
 central:=read_u32(a,0xFF324)>=110&&x>=2&&x<=6&&y>=4&&y<=7
 attacking_middle:=read_u32(a,0xFF324)>=110&&x>=2&&x<=6&&((side==0&&y>7)||(side==1&&y<4))&&!goal_box
 wide:=read_u32(a,0xFF324)>=106&&side==0&&x>=7&&x<=8&&y>=4&&y<=7
 flank:=read_u32(a,0xFF324)>=110&&y>=4&&y<=7&&g.position_wide(x)
 live:=read_u32(a,0xFF324)>=110
 if !live&&!goal_box&&!recovery&&!middle&&!wide&&!central&&!flank&&!attacking_middle{return {ok=true,subject=p,boundary=0x006FCF2C}}
 distance,valid:=g.pitch_distance(x,y,4,side==0?i8(11):i8(0));if !valid{return {subject=p}}
 value,ok:=n.sb_f32(transmute(u32)distance);if !ok{return {subject=p}}
 phase:=i32(i8(n.sb_ftol(n.sb_add(n.sb_mul(value,n.sb_int(9),s.model.precision),n.sb_f64(0x4004000000000000),s.model.precision))))/5*5
 s.loop_action_flags=u8(max(1,phase))
 code:=u32(0)
 if recovery{code=0x215B}else if wide{code=0x215F}
 if attacking_middle{code=0x2161}
 if flank{code=(side==0&&x<2)||(side==1&&x>6)?0x215D:0x215F}
 if live {
  actual,valid:=loop_position_message_code(s,table,side,x,y);if !valid{return {subject=p}}
  code=actual
 }
 if code!=0 {
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,transmute(u32)i32(i8(s.loop_action_flags)),1}
  if loop_action_checkpoint(s,0x006FD2A1)||(read_u32(a,0xFF324)>=107&&s.loop_checkpoint==0x006FD2A1){return {ok=true,subject=p,boundary=0x006FD2A1}}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message)
  if !message.ok||message.boundary!=0{return message}
 }
 return loop_action_classify(s,table,p)
}

// Shared by 006F0ED5 and 006FCF2C after the rare-message roll.
loop_position_message_code :: proc(s:^Match_State,table:[]i32,side:u8,x,y:i8)->(u32,bool) {
 left:=(side==0&&x<2)||(side==1&&x>6)
 right:=(side==0&&x>6)||(side==1&&x<2)
 switch {
 case (side==0&&y>7)||(side==1&&y<4):
  if left{return 0x2160,true}
  if right{return 0x2162,true}
  if g.position_box_target(u8(side==0),x,y){return 0,true}
  return 0x2161,true
 case (side==0&&y<4)||(side==1&&y>7):
  if left{return 0x215A,true}
  if right{return 0x215C,true}
  return 0x215B,true
 case:
  if left{return 0x215D,true}
  if right{return 0x215F,true}
  if x>=3&&x<=5&&(y==5||y==6){
   draw,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return 0,false}
   if draw!=0{return 0x215E,true}
  }
 }
 return 0,true
}

// Normal command flags, 006FD2A6..006FD647, from actual coordinates/roles.
loop_action_classify :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];args:=s.loop_action_args;action:=u8(args[2]);side:=a[p+0x27]
 if action==7||(action==8||action==94)&&read_u32(a,0xFF324)>=110{
  sx,tx:=i8(args[0]),i8(args[5]);flags:=u8(0)
  if (side==0&&sx<3)||(side==1&&sx>5){flags=1}else if(side==1&&sx<3)||(side==0&&sx>5){flags=2}
  delta:=i8(abs(int(sx)-4)-abs(int(sx)-int(tx)))
  if delta>0{flags|=8}else if delta<0{flags|=4}
  s.loop_action_flags=flags;s.loop_selector_values[0]=transmute(u32)i32(tx);s.loop_accept_values[3]=transmute(u32)i32(i8(args[6]))
  if loop_action_checkpoint(s,0x006FD647){return {ok=true,subject=p,boundary=0x006FD647}}
  return loop_action_message(s,table,p)
 }
 if action==6||action==8||action==0x5E{return {ok=true,subject=p,boundary=0x006FD5BF}}
 sx,sy,tx,ty:=i8(args[0]),i8(args[1]),i8(args[5]),i8(args[6]);flags:=u8(0)
 if args[4]!=0{
  q:=int(args[4]-FIXTURE_BASE);if q<PLAYERS||q+STRIDE>len(a){return {subject=p}}
  if role_query(a,0,q)==1{flags|=0x80}
 }
 if (side==0&&ty>sy)||(side==1&&ty<sy){flags|=1}else if(side==0&&ty<sy)||(side==1&&ty>sy){flags|=8}
 dy,dx:=abs(int(ty)-int(sy)),abs(int(tx)-int(sx))
 if dy<2{
  if ((side==0&&tx<sx)||(side==1&&tx>sx))&&dy<=dx{flags|=2}else if ((side==0&&tx>sx)||(side==1&&tx<sx))&&dy<=dx{flags|=4}
 }
 if !g.position_box_target(u8(side==0),i8(a[p+0x102]),i8(a[p+0x103]))&&g.position_box_target(u8(side==0),tx,ty){flags|=0x10}
 if g.position_end(side,i8(a[p+0x103]))||(side==0&&i32(ty)>i32(sy)+3)||(side==1&&i32(ty)<i32(sy)-3){
  if g.position_wide(tx){
   if (side==0&&tx<sx&&tx<2)||(side==1&&tx>sx&&tx>6){flags|=0x20}else if(side==0&&tx>sx&&tx>6)||(side==1&&tx<sx&&tx<2){flags|=0x40}
  }
 }
 if tx==4&&(ty== -1||ty==12){
  if read_u32(a,0xFF324)<124{return {ok=true,subject=p,boundary=0x006FD4DE}}
  //006FD4DE..006FD5BA uses the actual stored path distance, including
  // any prior scatter. The deferred211F message is caller local+54.
  distance,valid:=n.sb_f32(s.loop_accept_values[1]);if !valid{return {subject=p}}
  attacking_end:=side==0&&ty==12||side==1&&ty== -1
  if attacking_end&&n.sb_compare(distance,n.sb_int(2))<0{
   s.loop_action_args[2]=action==61?u32(92):u32(93)
  }else if i8(a[0x8EA9])<4&&action!=92&&action!=93{
   s.loop_accept_values[2]=0x211F
  }
 }
 s.loop_action_flags=flags;s.loop_selector_values[0]=transmute(u32)i32(tx)
 s.loop_accept_values[3]=transmute(u32)i32(ty)
 if loop_action_checkpoint(s,0x006FD647){return {ok=true,subject=p,boundary=0x006FD647}}
 return loop_action_message(s,table,p)
}

// Reached command0x3C message dispatch with the actual seven stack arguments.
loop_action_message :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];args:=s.loop_action_args
 if args[2]==52&&read_u32(a,0xFF324)>=110 {
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  code:=u32(0x1F80)
  if read_u32(a,0xFF324)>=129 {
   //006FDED8: the actual stored path distance selects2130 below3.
   //Otherwise006CB960 classifies the target before the2131/1F80 split.
   distance,valid:=n.sb_f32(s.loop_accept_values[1]);if !valid{return {subject=p}}
   if n.sb_compare(distance,n.sb_int(3))<0{code=0x2130
   }else if !g.position_box_target(u8(a[p+0x27]==0),i8(args[5]),i8(args[6])){code=0x2131}
  }
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==90 {
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={0x1F7E,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==55{
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  code:=g.position_wide(i8(args[5]))?u32(0x21BC):u32(0x1F7D)
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==54{
  if args[4]==0{return {ok=true,subject=p,boundary=0x006FE03D}}
  q,ok:=loop_record(a,args[4],STRIDE);if !ok{return {subject=p}}
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={0x1F7B,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(q[0x2E]),u32(q[0x27]),transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==62{
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={0x2134,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==91{
  ty:=i8(args[6]);code:=u32(0x1F6F)
  if ty<0||ty>=12{
   if read_u32(a,0xFF324)<137||loop_action_checkpoint(s,0x006FD7AF){return {ok=true,subject=p,boundary=0x006FD7AF}}
   code=0x2119
   if i8(args[5])!=4{
    draw,ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !ok{return {subject=p}}
    if draw!=0{code=0x210D}
   }
  }
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==92{
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={0x1F71,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==93&&read_u32(a,0xFF324)>=110{
  code:=u32(0x1F72)
  masks:=[7]u8{0x10,0x20,0x40,2,4,1,8}
  offsets:=[7]u32{4,5,6,1,2,0,3}
  for mask,j in masks{if s.loop_action_flags&mask!=0{code=0x20AE+offsets[j];break}}
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==9{
  ty:=i8(args[6]);side:=a[p+0x27]
  if (ty>=12&&side==1)||(ty<0&&side==0){return {ok=true,subject=p,boundary=0x006FD686}}
  code:=g.position_box_target(side,i8(a[p+0x102]),i8(a[p+0x103]))?u32(0x1F70):u32(0x2157)
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1}
  return loop_commentary(s,table,p)
 }
 if args[2]==7||(args[2]==8||args[2]==94)&&read_u32(a,0xFF324)>=110{
  flags:=s.loop_action_flags
  code:=args[2]==7?u32(0x21E4):u32(0x1F73)
  if flags&3!=0 {
   if read_u32(a,0xFF324)<110{return {ok=true,subject=p,boundary=0x006FD647}}
   base:=args[2]==7?u32(0x20C4):u32(0x20B8)
   code=base+u32(flags&3)
   if flags&8!=0{code+=4}else if flags&4!=0{code+=2}
   if s.loop_action_previous_state!=0{code+=6}
  }
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1}
  if loop_action_checkpoint(s,0x0070030D){return {ok=true,subject=p,boundary=0x0070030D}}
  return loop_commentary(s,table,p)
 }
 if args[2]==0x3D {
  q,ok:=loop_record(a,args[4],STRIDE);if !ok{return {subject=p}}
  flags:=s.loop_action_flags;code:=u32(0x1F6D)
  if flags&0x80!=0&&flags&1==0{code=0x2148
  }else if g.position_box_target(u8(a[p+0x27]==0),i8(args[5]),i8(args[6])){code=0x21D5
  }else if flags&2!=0{code=0x20B6}else if flags&4!=0{code=0x20B7}else if flags&1!=0{code=0x20B5}else if flags&8!=0{code=0x20B8}
  s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
  s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(q[0x2E]),u32(q[0x27]),0,1}
  if loop_action_checkpoint(s,0x006FFAB7){return {ok=true,subject=p,boundary=0x006FFAB7}}
  return loop_commentary(s,table,p)
 }
 if (args[2]!=0x3C && args[2]!=0x1F&&args[2]!=11)||args[4]==0{return {ok=true,subject=p,boundary=0x006FD647}}
 q:=int(args[4]-FIXTURE_BASE);if q<PLAYERS||q+STRIDE>len(a){return {subject=p}}
 flags:=s.loop_action_flags;code:=u32(args[2]==11?0x1F69:args[2]==0x1F ? 0x1F67 : 0x1F6B);extra:=transmute(u32)i32(i8(u8(s.loop_accept_values[4])))
 boxed:=false
 if args[2]==11{
  selector:=u8(a[p+0x27]==0)
  if g.position_box_target(selector,i8(a[q+0x102]),i8(a[q+0x103]))&&g.position_box_target(selector,i8(a[p+0x102]),i8(a[p+0x103])){
   distance,valid:=n.sb_f32(s.loop_accept_values[1]);if !valid{return {subject=p}}
   boxed=n.sb_compare(distance,n.sb_int(2))<0
  }
 }
 if flags&0x80!=0&&flags&1==0{code=args[2]==0x3C ? 0x214C : 0x214A;extra=0
 }else if boxed{code=0x2021}else{
  base:=u32(args[2]==11?0x205A:args[2]==0x1F ? 0x2022 : 0x2076)+u32(args[2]==0x1F&&a[0x8EA9]!=0)*28+u32(args[3]!=0)*14+u32(s.loop_action_previous_state!=0)*7
  masks:=[7]u8{0x10,0x20,0x40,2,4,1,8};offsets:=[7]u32{4,5,6,1,2,0,3}
  for mask,j in masks{if flags&mask!=0{code=base+offsets[j];break}}
 }
 s.loop_selector_values[0]=args[2]-6;s.loop_accept_values[6]=args[2]
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),extra,u32(read_u32(a,0x8F7A)!=0)}
 if loop_action_checkpoint(s,0x006FFAB7){return {ok=true,subject=p,boundary=0x006FFAB7}}
 return loop_commentary(s,table,p)
}
