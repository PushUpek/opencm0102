package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006F60A3, no event: threshold and the reached non-keeper deflection.
loop_intercept_outcome :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;args:=s.loop_intercept_args
 distance,valid:=n.sb_f32(args[3]);if !valid{return {subject=p}}
 value:=n.sb_sub(n.sb_int(1500),n.sb_mul(n.sb_mul(distance,distance,pc),n.sb_int(100),pc),pc)
 value=n.sb_add(value,n.sb_int(i32(i8(a[0x8EAA]))*100),pc)
 threshold:=max(i16(160),i16(n.sb_ftol(value)));score:=i16(s.loop_intercept_values[2])
 if !(score<threshold||n.sb_compare(distance,n.sb_int(1))<0||n.sb_compare(distance,n.sb_int(i32(i8(a[0x8EAA]))+1))<=0){
  if read_u32(a,0xFF324)>=110 && s.loop_checkpoint==0 {
   return loop_intercept_control(s,table,p)
  }
  return {ok=true,subject=p,boundary=0x006F60EB}
 }
 if args[4]!=0{put_u16(a,p+0x35,read_u16(a,p+0x35)+10);a[p+0x12]+=1}
 if role_query(a,0,p)==1&&g.position_box_target(a[p+0x27],i8(a[p+0x102]),i8(a[p+0x103])){
  if read_u32(a,0xFF324)>=116&&s.loop_checkpoint==0{return loop_intercept_keeper_deflect(s,table,p)}
  return {ok=true,subject=p,boundary=0x006F69E5}
 }
 s.loop_action_message={s.loop_intercept_values[1]<3?u32(0x213E):u32(0x1F71),FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1}
 if s.loop_checkpoint==0x006F6ACC{return {ok=true,subject=p,boundary=0x006F6ACC}}
 deflect:=loop_intercept_deflect(s,table,p);if !deflect.ok||deflect.boundary!=0{return deflect}
 busy,busy_ok:=r.bounded(&s.model.random,table,2,pc);if !busy_ok{return {subject=p}}
 a[p+0x2B]+=u8(busy);put_u16(a,p+0x198,u16(s.loop_intercept_values[3]))
 return deflect
}

// 006F6127: a successful interception brings the ball under control.
loop_intercept_control :: proc(s: ^Match_State, table: []i32, p: int) -> Loop_Off_Ball {
 a := s.fixture.arena[:]
 if s.loop_intercept_args[4]!=0 {
  a[p+0x12] += 1
  put_u16(a,p+0x35,read_u16(a,p+0x35)+28)
 }
 a[p+0x2B] += 1
 side := a[p+0x27]
 code := u32(0)
 if role_query(a,0,p)==1 && g.position_box_target(side,i8(a[p+0x102]),i8(a[p+0x103])) {
  code = 0x1FE2
 } else if i8(a[0x8EA9])<4 {
  code = 0x1F5F
 }
 if code!=0 {
  message := loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
  if !message.ok || message.boundary!=0 {return message}
 }
 if !set_carrier(a,p) {return {subject=p}}
 action := u16(s.loop_intercept_values[3])
 put_u16(a,p+0x198,action)

 draw, ok := r.bounded(&s.model.random,table,20,s.model.precision)
 if !ok {return {subject=p}}
 minute := i8(i16(read_u16(a,0x8ED0))/11)
 cutoff := i8(draw+65)
 attempted, controlled := a[p+4], a[p+5]
 eligible := a[p+6]>1
 code = 0x21CD
 if action==21 {
  cutoff = i8(draw+55)
  attempted, controlled = a[p+7], a[p+8]
  eligible = controlled>3 && a[p+9]!=0
  code = 0x21CE
 }
 side_flag := 0xF5F3
 if side!=0 {side_flag = 0xF5BD}
 if minute>cutoff && a[side_flag]==0 && attempted!=0 && f64(f32(controlled)/f32(attempted))>0.725 &&
    eligible && i16(read_u16(a,p+0x35))>6750 && a[p+0xFD]==0 {
  message := loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),u32(a[p+0x2E]),u32(side),0,1})
  if !message.ok || message.boundary!=0 {return message}
  a[p+0xFD] = 1
 }
 return {ok=true,subject=p,accepted=true}
}

// 006F5E4E and 006F6ACC share commentary and the placement call.
loop_intercept_deflect :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 message:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !message.ok||message.boundary!=0{return message}
 put_u32(a,0x4782,read_u32(a,0x4782)-300)
 spread,ok:=r.bounded(&s.model.random,table,i32(i8(a[0x8EAA])),pc);if !ok{return {subject=p}}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=pc}
 input:=Action_Result_Input{x=a[p+0x102],y=a[p+0x103],spread=i8(spread+1),target=i8(a[p+0x27]),flag5=0,flag6=1,keeper=p}
 placed,valid_place:=action_result(a,input,s.model.angles[:],nil,&source,203)
 if !valid_place{return {subject=p}}
 if placed.keeper_branch!=0{
  if placed.keeper_branch!=2||read_u32(a,0xFF324)<130{return {ok=true,subject=p,boundary=placed.keeper_branch==1?0x0070A910:0x0070C040}}
  //006CD9EB passes literal1.0 and the actual placement actor.
  keeper:=loop_goal_line_keeper(s,table,input.keeper,true,0x3F800000)
  if !keeper.ok||keeper.boundary!=0{return keeper}
  if a[0x8EB2]!=0{return {ok=true,subject=p,accepted=true}}
 }
 if s.loop_checkpoint==0x006CDA13{return {ok=true,subject=p,boundary=0x006CDA13}}
 follow:=loop_follow_ball(s,table,p,input.target)
 if !follow.ok||follow.boundary!=0{return follow}
 return {ok=true,subject=p,accepted=true}
}
