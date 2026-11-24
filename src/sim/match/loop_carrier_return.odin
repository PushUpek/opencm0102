package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Return from006F131A: reached AL0/flag30=0, then failed attempt effects.
loop_carrier_return :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];selected:=s.loop_carrier_selected;values:=s.loop_carrier_direction_values
 q:=int(selected[0]-FIXTURE_BASE);if q<PLAYERS||q+STRIDE>len(a){return {subject=p}}
 if a[0x8EBB]!=0&&g.position_box_target(u8(a[p+0x27]==0),i8(a[q+0x102]),i8(a[q+0x103])){
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F137A{return {ok=true,subject=p,boundary=0x006F137A}}
  possible:=g.action_post_special(i8(selected[2]))||values[2]!=0
  if !possible {
   draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,q+0x31))),s.model.precision);if !ok{return {subject=p}}
   possible=draw< -10
  }
  if possible {
   draw,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
   if draw!=0 {
    s.loop_action_message={0x2168,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1}
    message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
   }
  }
 }
 if values[0]!=0{
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F13E1{return {ok=true,subject=p,boundary=0x006F13E1}}
  return loop_carrier_apply(s,table,p,q,true)
 }
 if values[2]!=0{return {ok=true,subject=p,boundary=0x006F12C0}}
 put_u16(a,q+0x198,u16(i16(i8(selected[2]))));a[q+4]+=1
 role:=role_query(a,0,q)
 penalty:=u16(70);if role&0x30!=0&&role&0x880!=0{penalty=59}
 put_u16(a,q+0x35,read_u16(a,q+0x35)-penalty)
 if read_u32(a,0xFF324)<77{return {ok=true,subject=p,boundary=0x006F1EA6}}
 if a[p+0x1D]!=0{return {ok=true,subject=p,boundary=0x006F39AF}}
 score:=i16(s.loop_carrier_values[1])
 if score<1&&!(read_u32(a,0xFF324)>=156&&s.loop_carrier_args[5]==4){
  field,valid:=n.sb_f32(read_u32(a,p+0xE5));if !valid{return {subject=p}}
  bound:=n.sb_ftol(n.sb_add(n.sb_mul(field,n.sb_int(5),s.model.precision),n.sb_int(75),s.model.precision))
  draw,ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !ok{return {subject=p}}
  if draw==0&&i16(selected[1])<score{return {ok=true,subject=p,boundary=0x006F39AF}}
 }
 if score>i16(selected[1]){
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F283A{return {ok=true,subject=p,boundary=0x006F283A}}
  return loop_carrier_outscore(s,table,p,q,score)
 }
 possible:=g.action_post_special(i8(selected[2]))||values[2]!=0
 if !possible{
  draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,q+0x31))),s.model.precision);if !ok{return {subject=p}};possible=draw< -10
 }
 if possible&&g.position_box_target(a[q+0x27],i8(a[q+0x102]),i8(a[q+0x103])){
  draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  if draw==0{return {ok=true,subject=p,boundary=0x006F1FBB}}
 }
 code:=u32(0x1F62)
 if selected[2]!=19 {
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F1F5E{return {ok=true,subject=p,boundary=0x006F1F5E}}
  switch selected[2] {
  case 1:return {ok=true,subject=p,boundary=0x006F1F7C}
  case 33,45:
  case 34,44:code=0x2150
  case 41:code=0x1F61
  case 42,43:code=0x1F64
  case:code=0
  }
 }
 if code!=0 {
  s.loop_action_message={code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 }
 if !set_carrier(a,q){return {subject=p}}
 side:=a[p+0x27];x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if g.position_box_target(side,x,y){return {ok=true,subject=p,boundary=0x006F22DC}}
 loss:=u16(20);if side==0&&y<3||side==1&&y>8{loss=100}
 put_u16(a,p+0x35,read_u16(a,p+0x35)-loss)
 delta:=i16(u16(selected[1])-u16(score)-200);put_u16(a,q+0x19C,u16(clamp(delta,i16(-200),i16(200))))
 if read_u32(a,0xFF324)<78{return {ok=true,subject=p,boundary=0x006F235A}}
 return loop_carrier_ball(s,table,p,q)
}

// Same actual006CD770 arguments as the existing contest-ball caller.
loop_carrier_ball :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];command:=u8(s.loop_carrier_selected[2]);limit:=command==19?i16(400):(command==33||command==45)?i16(250):i16(100)
 if i16(read_u16(a,q+0x19C))>=limit||a[0x8EA9]==4||a[0x8EA9]==255{return {ok=true,subject=p,boundary=0x006F2448}}
 placed := loop_contest_place_ball(s,table,p)
 if !placed.ok || placed.boundary!=0 {return placed}
 if read_u32(a,0xFF324)<79{return {ok=true,subject=p,boundary=0x006F23CD}}
 s.loop_contest_busy_flag=0
 if a[0x8EB2]==0{
  if !loop_contest_busy(s,table,q) {return {subject=p}}
  s.loop_contest_busy_flag=1
 }
 if read_u32(a,0xFF324)<80{return {ok=true,subject=p,boundary=0x006F2685}}
 return loop_carrier_complete(s,table,p,q)
}

// 006F235A and 006F91F9 pass the same arguments to 006CD770.
loop_contest_place_ball :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 side:=a[p+0x27];if side>1{return {subject=p}}
 s.loop_contest_ball_args={u32(a[p+0x102]),u32(a[p+0x103]),1,u32(side==0),0,1,0}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 input:=Action_Result_Input{x=a[p+0x102],y=a[p+0x103],spread=1,target=i8(side==0),flag5=0,flag6=1,keeper= -1}
 placed,ok:=action_result(a,input,s.model.angles[:],nil,&source,203);if !ok{return {subject=p}}
 if placed.keeper_branch!=0{return {ok=true,subject=p,boundary=placed.keeper_branch==1?0x0070A910:0x0070C040}}
 if placed.boundary==ACTION_RESULT_FOLLOW{follow:=loop_follow_ball(s,table,p,input.target);if !follow.ok||follow.boundary!=0{return follow}}
 return {ok=true,subject=p}
}

loop_contest_busy :: proc(s:^Match_State,table:[]i32,q:int)->bool {
 a:=s.fixture.arena[:]
 first,first_ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !first_ok{return false}
 second,second_ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !second_ok{return false}
 bound:=3-i32(i32(i8(a[q+0x10D]))>first)-i32(i32(i8(a[q+0x10C]))>second)
 busy,busy_ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !busy_ok{return false}
 a[q+0x2B]=u8(busy)
 return true
}

//006F2685 suffix, retaining the actual source-position bonus and busy flag.
loop_carrier_complete :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];a[q+5]+=1
 bonus:=u16(s.loop_contest_busy_flag!=0?120:200);if role_query(a,0,q)&6==0{bonus*=2}
 y:=i8(a[p+0x103]);deep:=y<3||y>8
 if !deep{bonus=u16(n.sb_ftol(n.sb_mul(n.sb_int(i32(i16(bonus))),n.sb_f64(0x3FEB333333333333),s.model.precision)))}
 put_u16(a,q+0x35,read_u16(a,q+0x35)+bonus)
 if s.loop_carrier_args[4]!=0{return {ok=true,subject=p,boundary=0x006F279B}}
 dx:=abs(int(i8(a[q+0x102]))-4);dy:=abs(int(i8(a[q+0x103]))-(a[q+0x27]==0?0:11));if dx>8||dy>11{return {subject=p}}
 distances:=g.DISTANCE_BITS;distance,valid:=n.sb_f32(distances[dy*9+dx]);if !valid{return {subject=p}}
 eligible:=true
 if n.sb_compare(distance,n.sb_int(1))>0{ok:bool;eligible,ok=coarse_relation(a,q);if !ok{return {subject=p}}}
 if eligible{
  put_u16(a,q+0x35,read_u16(a,q+0x35)+300);a[q+6]+=1
  draw,ok:=r.bounded(&s.model.random,table,i32(i8(a[q+0x17]))*30+50,s.model.precision);if !ok{return {subject=p}}
  if draw==0{return {ok=true,subject=p,boundary=0x006F27C4}}
 }
 a[p+0x2B]+=u8(s.loop_carrier_selected[4])
 if s.loop_contest_busy_flag!=0{
  draw,ok:=r.bounded(&s.model.random,table,7,s.model.precision);if !ok{return {subject=p}}
  if draw==0{
   s.loop_action_message={0x1F41,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1}
   message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
  }
 }
 s.loop_carrier_return_completed=true
 return {ok=true,subject=p}
}
