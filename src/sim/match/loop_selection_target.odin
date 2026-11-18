package match
import r "../random"
import g "../geometry"

// 006FA490: reached own-end branches, params (phase, 0).
// Other angle/position families and the acceptance suffix remain boundaries.
loop_selection_target :: proc(s:^Match_State,table:[]i32,p:int,phase:u8,variant:u8,caller:u32=0x00711F33)->Loop_Off_Ball {
 a:=s.fixture.arena[:];angle:=i16(read_u16(a,p+0x19A));x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if read_u32(a,0xFF324)>=110&&s.loop_checkpoint==0 {
  target,ok:=g.selection_action_target({x=x,y=y,ball_x=i8(a[0x8EA7]),ball_y=i8(a[0x8EA8]),side=a[p+0x27],angle=angle,
    phase=phase,variant=variant,field10b=a[p+0x10B],match_mode=i8(a[0x8EA9]),random=s.model.random,precision=s.model.precision},table)
  if !ok{return {subject=p}}
  s.model.random=target.random;a[p+0x2B]+=1
  s.loop_action_args={u32(u8(x)),u32(u8(y)),u32(target.command),1,0,u32(u8(target.x)),u32(u8(target.y))}
  s.loop_lookup_args={u32(a[p+0x27]),u32(u8(y)),u32(u8(target.y)),0}
  previous:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer{s.loop_accept_caller=previous}
  return loop_accept_prepare(s,table,p)
 }
 if read_u32(a,0xFF324)>=41&&caller==0x007137AC&&phase==255&&variant==0&&a[p+0x27]==1&&y>9&&x>=2&&x<=6&&angle>=140&&angle<=220{return loop_selection_phase255(s,table,p)}
 mode:=read_u32(a,0xFF324)
 if mode>=110&&phase==4&&s.loop_checkpoint==0{return loop_selection_phase4_complete(s,table,p,variant)}
 // 006FA592: wide attacking-end cross, followed by the common midpoint.
 if mode>=110&&caller==0x007134CE&&phase!=4&&variant==0&&a[p+0x10B]!=0&&(x<2||x>6){
  side:=a[p+0x27];goal_y:=side==0?i8(11):i8(0)
  distance,known:=g.pitch_distance(x,y,4,goal_y);if !known{return {subject=p}}
  if distance<5 {
   vertical,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
   horizontal,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}
   tx,ty:=i8(horizontal+3),side==0?i8(11-vertical):i8(vertical)
   if phase!=255&&((side==0&&y>=2)||(side==1&&y<=9)){
    left:=(side==1&&angle>310)||(side==0&&angle>180&&angle<230)||(angle>220&&angle<320)
    right:=(side==1&&angle<50)||(angle>40&&angle<140)||(side==0&&angle>130&&angle<=180)
    anchor_x:=i32(1)
    if !left{if right{anchor_x=7}else{draw,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}};anchor_x=draw==0?7:1}}
    anchor_y:=side==0?min(i32(10),i32(y)+5):max(i32(1),i32(y)-5)
    tx=i8((anchor_x+i32(tx))/2);ty=i8((anchor_y+i32(ty))/2)
   }
   a[p+0x2B]+=1
   s.loop_action_args={u32(u8(x)),u32(u8(y)),94,1,0,u32(u8(tx)),u32(u8(ty))}
   s.loop_lookup_args={u32(side),u32(u8(y)),u32(u8(ty)),0}
   previous:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer{s.loop_accept_caller=previous}
   return loop_accept_prepare(s,table,p)
  }
 }
 backward_min:=mode>=110?i16(140):i16(181)
 backward:=mode>=27&&caller==0x00711F33&&angle>=backward_min&&x>=2&&x<=6
 flank:=mode>=110&&caller==0x007137AC&&angle>130&&x>=0&&x<=8
 if (backward||flank)&&phase==4&&variant==0&&a[p+0x27]==1&&y>=6&&y<=9&&angle<=220&&a[p+0x10B]!=0{return loop_selection_phase4_vertical(s,table,p)}
 if mode>=110&&(caller==0x00711F33||caller==0x007137AC)&&phase==4&&variant==0&&a[p+0x27]==0&&y>=2&&y<=5&&x>=2&&x<=6&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>=320&&angle<=359)){
  return loop_selection_phase4_vertical(s,table,p)
 }
 if mode>=110&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==1&&y>=2&&y<=5&&x>=2&&x<=6&&a[p+0x10B]!=0&&angle>=230&&angle<320{
  return loop_selection_phase4_side0(s,table,p)
 }
 if mode>=110&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==0&&y>=6&&y<=8&&x>=2&&x<=6&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>=320&&angle<=359)){
  return loop_selection_phase4_forward(s,table,p)
 }
 if mode>=110&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==0&&y>=6&&y<=11&&x>=0&&x<=8&&a[p+0x10B]!=0&&angle>180&&angle<320{
  return loop_selection_phase4_flank(s,table,p,false)
 }
 if mode>=110&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==0&&y>=2&&y<6&&x>=2&&x<=6&&a[p+0x10B]!=0&&angle>310&&angle<320{
  up,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
  // 006FA83E and 006FA88B, then the phase-4 left-hand midpoint.
  tx:=i8((1+i32(i8(a[0x8EA7]))-left-2)/2)
  ty:=i8((min(i32(10),i32(y)+3)+i32(i8(a[0x8EA8]))+up+2)/2)
  a[p+0x2B]+=1
  s.loop_action_args={u32(u8(x)),u32(u8(y)),91,1,0,u32(u8(tx)),u32(u8(ty))}
  s.loop_lookup_args={0,u32(u8(y)),u32(u8(ty)),0}
  previous:=s.loop_accept_caller
  s.loop_accept_caller=0x006FAB59
  defer {s.loop_accept_caller=previous}
  return loop_accept_prepare(s,table,p)
 }
 if mode>=110&&caller==0x007137AC&&phase==2&&variant==0&&a[p+0x27]==0&&y>=6&&y<=8&&x>=0&&x<=8&&a[p+0x10B]!=0&&angle>=50&&angle<=180{
  return loop_selection_lateral(s,table,p)
 }
 if mode>=110&&phase==3&&variant==0&&a[p+0x27]==1&&y>=0&&y<=5&&x>=2&&x<=6&&a[p+0x10B]!=0&&angle>40&&angle<=130{
  return loop_selection_lateral(s,table,p)
 }
 if mode>=110&&caller==0x00713722&&phase==1&&variant==0&&a[p+0x27]==0&&y>=6&&y<=11&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>319&&angle<=359)){
  distance,known:=g.pitch_distance(x,y,4,11);if !known{return {subject=p}}
  if distance<5{return {ok=true,subject=p,boundary=0x006FA490}}
  // 006FA72A advances the ball and 006FAA86 chooses the lateral anchor.
  up,ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !ok{return {subject=p}}
  left,left_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !left_ok{return {subject=p}}
  right,right_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !right_ok{return {subject=p}}
  anchor,anchor_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !anchor_ok{return {subject=p}}
  tx:=i8((i32(i8(a[0x8EA7]))-left+right+(anchor==0?7:1))/2)
  ty:=i8((i32(i8(a[0x8EA8]))+up+2+10)/2)
  a[p+0x2B]+=1
  s.loop_action_args={u32(u8(x)),u32(u8(y)),93,1,0,u32(u8(tx)),u32(u8(ty))}
  s.loop_lookup_args={0,u32(u8(y)),u32(u8(ty)),0}
  previous:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59
  defer {s.loop_accept_caller=previous}
  return loop_accept_prepare(s,table,p)
 }
 if read_u32(a,0xFF324)>=23&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==0&&y>=6&&x>=2&&x<=6&&angle>=181&&angle<=220&&a[p+0x10B]!=0{return loop_selection_phase4_side0(s,table,p)}
 if s.loop_checkpoint_selection_phase4&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==1&&y<6&&x>=2&&x<=6&&angle>=181&&angle<=220&&a[p+0x10B]!=0{return loop_selection_phase4(s,table,p)}
 if read_u32(a,0xFF324)>=98&&caller==0x00711F33&&phase==4&&variant==0&&a[p+0x27]==0&&y>=0&&y<2&&x>=2&&x<=6&&angle>310&&angle<=359&&a[p+0x10B]!=0{
  return loop_selection_phase4_own_end(s,table,p)
 }
 if read_u32(a,0xFF324)>=104&&caller==0x00711F33&&phase==4&&variant==0&&a[p+0x27]==1&&y>=10&&y<=11&&x>=2&&x<=6&&angle>40&&angle<131&&a[p+0x10B]!=0{
  return loop_selection_phase4_own_end(s,table,p)
 }
 if read_u32(a,0xFF324)>=108&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==1&&y>=2&&y<=5&&x>=2&&x<=6&&angle>220&&angle<=310&&a[p+0x10B]==0{
  return loop_selection_phase4_flank(s,table,p,false)
 }
 if mode>=110&&caller==0x007137AC&&phase==4&&variant==0&&a[p+0x27]==1&&y>=2&&y<=5&&x>=2&&x<=6&&angle>=0&&angle<140&&a[p+0x10B]!=0{
  return loop_selection_phase4_flank(s,table,p,true)
 }
 side:=a[p+0x27]
 from_high_left:=mode>=110&&side==1&&y>=10&&y<=11&&angle>220&&angle<230
 from_high_end:=side==1&&y>=10&&angle>=181&&angle<=220
 from_low_end:=mode>=110&&side==0&&y>=0&&y<2&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>319&&angle<=359))
 left_from_low_end:=mode>=110&&side==0&&y>=0&&y<2&&a[p+0x10B]!=0&&angle>=181&&angle<=310
 forward_midpoint:=mode>=110&&side==0&&y==2&&phase==2&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>319&&angle<=359))
 high_forward_midpoint:=mode>=110&&caller==0x00713722&&side==1&&x>=0&&x<=8&&y>=6&&y<=9&&a[p+0x10B]!=0&&angle>=140&&angle<=220
 left_midpoint:=mode>=110&&side==1&&y==9&&phase==1&&a[p+0x10B]!=0&&angle>230&&angle<=310
 right_midpoint:=mode>=110&&side==1&&y==9&&phase==3&&a[p+0x10B]!=0&&angle>40&&angle<131
 standard_caller:=(caller==0x00711F33||from_high_left)&&((x>=2&&x<=6)||(left_from_low_end&&x>=0&&x<=8))
 standard_target:=from_high_end||from_high_left||from_low_end||left_from_low_end||forward_midpoint||left_midpoint||right_midpoint
 if !(high_forward_midpoint||(standard_caller&&standard_target))||phase==4||phase==255||variant!=0{return {ok=true,subject=p,boundary=0x006FA490}}
 dx,dy:i32
 if left_from_low_end||left_midpoint||right_midpoint {
  // 006FA95C draws the two lane offsets before the lateral displacement.
  first,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
  second,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}
  lateral,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  dx,dy=(right_midpoint?lateral+3:-lateral-3),-first+second+(left_from_low_end?2:-2)
 } else if from_high_left {
  vertical,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  left,valid:=r.bounded(&s.model.random,table,5,s.model.precision);if !valid{return {subject=p}}
  dx,dy=-left-3,-vertical-4
 } else {
  vertical,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  first,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
  second,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}
  dx,dy=-first+second,(from_low_end||forward_midpoint)?vertical+4:-vertical-4
 }
 tx,ty:=i8(i32(i8(a[0x8EA7]))+dx),i8(i32(i8(a[0x8EA8]))+dy)
 if forward_midpoint||high_forward_midpoint {
  // The lane anchor is randomized before averaging both coordinates.
  anchor,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  anchor_y:=high_forward_midpoint?max(i32(1),i32(y)-5):i32(y)+5
  tx=i8((i32(tx)+(anchor==0?7:1))/2)
  ty=i8((i32(ty)+anchor_y)/2)
 }else if left_midpoint||right_midpoint {
  tx=i8((i32(tx)+(right_midpoint?7:1))/2)
  ty=i8((i32(ty)+i32(y)-5)/2)
 }
 a[p+0x2B]+=1
 s.loop_action_args={u32(u8(x)),u32(u8(y)),9,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 if s.loop_checkpoint==0x006FAB59&&!s.loop_checkpoint_selection_phase4{return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// Side 0 at or beyond midfield, facing goal with flag14 set.
loop_selection_phase4_forward :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 up,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
 right,right_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !right_ok{return {subject=p}}
 direction,direction_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !direction_ok{return {subject=p}}
 anchor_x:=direction==0?i32(7):i32(1)
 anchor_y:=min(i32(10),i32(i8(a[p+0x103]))+3)
 tx:=i8((anchor_x+i32(i8(a[0x8EA7]))-left+right)/2)
 ty:=i8((anchor_y+i32(i8(a[0x8EA8]))+up+1)/2)
 a[p+0x2B]+=1
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),92,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// 006FA73C: flag13 only, followed by the right-hand midpoint.
loop_selection_lateral :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 down,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
 up,up_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !up_ok{return {subject=p}}
 right,right_ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !right_ok{return {subject=p}}
 side:=a[p+0x27]
 tx:=i8((i32(i8(a[0x8EA7]))+right+2+7)/2)
 row_adjust:i32=side==0?12:-1
 ty:=i8((i32(i8(a[0x8EA8]))-down+up+row_adjust)/2)
 a[p+0x2B]+=1
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),93,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// The reached phase-4 own-end routes skip midpoint correction.
loop_selection_phase4_own_end :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 up,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
 right,right_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !right_ok{return {subject=p}}
 // The same three draws are assigned in a different order on side 1.
 tx,ty:=u8(i32(i8(a[0x8EA7]))-left+right),u8(i32(i8(a[0x8EA8]))+up+2)
 if a[p+0x27]==1{
  tx=u8(i32(i8(a[0x8EA7]))+right+2)
  ty=u8(i32(i8(a[0x8EA8]))-up+left)
 }
 a[p+0x2B]+=1
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),91,1,0,u32(tx),u32(ty)}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(ty),0}
 mode:=read_u32(a,0xFF324)
 if mode==98||(mode==104&&a[p+0x27]==1){return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// 006FA655: attacking half with a lateral angle flag.
loop_selection_phase4_flank :: proc(s:^Match_State,table:[]i32,p:int,rightward:bool)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 down,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 up,up_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !up_ok{return {subject=p}}
 lateral,lateral_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !lateral_ok{return {subject=p}}
 step:=i8(lateral)+1
 tx:=i8(a[0x8EA7])+(rightward?step:-step)
 ty:=i8(a[0x8EA8])-i8(down)+i8(up)
 skip:=i32(1)
 if a[p+0x10B]==0 {
  valid:bool;skip,valid=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
 }
 if skip!=0{
  anchor_x:=rightward?i8(7):i8(1)
  y:=i8(a[p+0x103])
  anchor_y:=a[p+0x27]==0?min(i8(10),y+3):max(i8(1),y-3)
  tx=i8((i32(anchor_x)+i32(tx))/2)
  ty=(anchor_y+ty)/2
 }
 a[p+0x2B]+=1
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),92,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 if read_u32(a,0xFF324)==108{return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// Reached 007137A7 caller: side1, forward facing, phase4, y<6, p10B!=0.
loop_selection_phase4 :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 dy,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 left,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}}
 right,good:=r.bounded(&s.model.random,table,2,s.model.precision);if !good{return {subject=p}}
 tx,ty:=i8(u8(i32(i8(a[0x8EA7]))-left+right)),i8(u8(i32(i8(a[0x8EA8]))-dy-1))
 direction,good_direction:=r.bounded(&s.model.random,table,2,s.model.precision);if !good_direction{return {subject=p}}
 anchor_x:=direction==0?i32(7):i32(1);anchor_y:=i32(1)
 for i32(i8(a[p+0x103]))-anchor_y>3{anchor_y+=1}
 tx=i8((anchor_x+i32(tx))/2);ty=i8((anchor_y+i32(ty))/2)
 a[p+0x2B]+=1
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),92,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 if s.loop_checkpoint==0x006FAB59&&read_u32(a,0xFF324)<23{return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// Debug checkpoints in reused action code are qualified to the selection caller.
loop_action_checkpoint :: proc(s:^Match_State,address:u32)->bool {
 if read_u32(s.fixture.arena[:],0xFF324)>=53&&address==0x006FB4BC{return s.loop_checkpoint==address&&s.loop_action_args[2]==55&&s.loop_accept_caller==0x00710E0A}
 // State7 command55 has a distinct caller; earlier actions share this address.
 if read_u32(s.fixture.arena[:],0xFF324)>=52&&address==0x006FAF21{return s.loop_checkpoint==address&&s.loop_action_args[2]==55&&s.loop_accept_caller==0x00710E0A}
 // New006CFD70 checkpoint belongs to006FA250, not the older selection wrapper.
 if read_u32(s.fixture.arena[:],0xFF324)>=42&&address==0x006CFD70&&s.loop_accept_caller==0x006FAB59{return false}
 if read_u32(s.fixture.arena[:],0xFF320)>=4&&s.loop_action_args[2]==54{return s.loop_checkpoint==address}
 return s.loop_checkpoint==address&&(!s.loop_checkpoint_selection||s.loop_accept_caller==0x006FAB59)&&(!s.loop_checkpoint_selection_phase4||s.loop_action_args[2]==92||(read_u32(s.fixture.arena[:],0xFF324)>=27&&s.loop_action_args[2]==91))
}

// 006FAB5E: finish the selection caller, preserving its distinct return path.
loop_selection_return :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if !s.loop_action_accepted{return loop_dispatch_finish(s,p)}
 s.loop_lookup_args[0]=u32(a[p+0x27]);s.loop_lookup_args[1]=u32(a[p+0x103])
 if loop_action_checkpoint(s,0x006CFD70){return {ok=true,subject=p,boundary=0x006CFD70}}
 args:=s.loop_lookup_args;other:=read_u32(a,0xF5B6);attribute:=i8(0)
 if other!=0{record,ok:=loop_record(a,other,0x2A);if !ok{return {subject=p}};attribute=i8(record[0x29])}
 distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 result:=player_lookup(a,distances[:],{side=u8(args[0]),cell=i8(args[1]),lane=i8(args[2]),exclude=0,other_present=other!=0,other_byte=attribute},nil,&source)
 if !result.ok{return {subject=p}}
 s.loop_lookup_result=result.found?FIXTURE_BASE+result.player:0
 if loop_action_checkpoint(s,0x006FAB89){return {ok=true,subject=p,boundary=0x006FAB89}}
 if result.found {
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006FAB93{return {ok=true,subject=p,boundary=0x006FAB93}}
  q:=int(result.player)
  draw,draw_ok:=loop_boundary_state7_draw(s,table,q);if !draw_ok{return {subject=p}}
  if draw==0{
   if read_u32(a,0xFF324)<137||loop_action_checkpoint(s,0x006FAC41){return {ok=true,subject=p,boundary=0x006FAC41}}
   _=commentary_slot_write(a,0xFFFF,FIXTURE_BASE+u32(q),0,0,8,a[q+0x102],a[q+0x103],255,255)
   if a[0x8EB2]==0&&(i8(a[0x8EA7])<0||i8(a[0x8EA7])>=9||i8(a[0x8EA8])<0||i8(a[0x8EA8])>=12){return {ok=true,subject=p,boundary=0x006FAC77}}
   return loop_dispatch_finish(s,p)
  }
  side:=a[p+0x27]
  s.loop_action_message={0x1F78,FIXTURE_BASE,u32(a[q+0x2E]),u32(side),255,255,0,1}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
  _,effect_ok:=boundary_state7_apply(a,a[q:q+STRIDE],side,i8(a[q+0x102]),i8(a[q+0x103]));if !effect_ok{return {subject=p}}
  a[p+1]-=1
  return loop_dispatch_finish(s,p)
 }
 if a[0x8EB2]==0&&(i8(a[0x8EA7])<0||i8(a[0x8EA7])>=9||i8(a[0x8EA8])<0||i8(a[0x8EA8])>=12){return {ok=true,subject=p,boundary=0x006FAC77}}
 return loop_dispatch_finish(s,p)
}

// Phase4 with flags12=1 and14=0 (side0 angle181..220, side1 angle230..319). Its vertical
// jitter has two RNG(2) calls and its horizontal anchor is fixed at1.
loop_selection_phase4_side0 :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 down,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 up,up_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !up_ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
 ty:=i8(u8(i32(i8(a[0x8EA8]))-down+up));tx:=i8(u8(i32(i8(a[0x8EA7]))-left-1))
 anchor_y:=i32(10)
 if a[p+0x27]==0{for anchor_y-i32(i8(a[p+0x103]))>3{anchor_y-=1}
 }else{anchor_y=1;for i32(i8(a[p+0x103]))-anchor_y>3{anchor_y+=1}}
 tx=i8((1+i32(tx))/2);ty=i8((anchor_y+i32(ty))/2)
 a[p+0x2B]+=1;s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),92,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 if read_u32(a,0xFF324)<24||(s.loop_checkpoint==0x006FAB59&&read_u32(a,0xFF324)<27){return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// 006FA7F6: phase4 vertical selection, with neither lateral flag set.
loop_selection_phase4_vertical :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 dy,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
 right,right_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !right_ok{return {subject=p}}
 side:=a[p+0x27]
 step:=side==0?dy+2:-dy-2
 tx,ty:=i8(u8(i32(i8(a[0x8EA7]))-left+right)),i8(u8(i32(i8(a[0x8EA8]))+step))
 direction,direction_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !direction_ok{return {subject=p}}
 anchor_x:=direction==0?i32(7):i32(1)
 y:=i32(i8(a[p+0x103]))
 anchor_y:=side==0?min(i32(10),y+3):max(i32(1),y-3)
 tx=i8((anchor_x+i32(tx))/2);ty=i8((anchor_y+i32(ty))/2)
 a[p+0x2B]+=1
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),91,1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(u8(ty)),0}
 if read_u32(a,0xFF324)<28{return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// Phase255, side1 y>9, BL=1 and flags12=13=14=0. FAA15 skips midpoint.
loop_selection_phase255 :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 dy,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !left_ok{return {subject=p}}
 right,right_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !right_ok{return {subject=p}}
 tx,ty:=u8(i32(i8(a[0x8EA7]))-left+right),u8(i32(i8(a[0x8EA8]))-dy-4)
 a[p+0x2B]+=1;s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),62,1,0,u32(tx),u32(ty)}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(ty),0}
 if read_u32(a,0xFF324)<42{return {ok=true,subject=p,boundary=0x006FAB59}}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// 006FA490 phase4: angle flags, ordered jitter and optional midpoint.
// Attacking-half command92 steps by one; defending-half command91 by two.
loop_selection_phase4_complete :: proc(s:^Match_State,table:[]i32,p:int,variant:u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[p+0x27]
 if side>1{return {subject=p}}
 angle:=i16(read_u16(a,p+0x19A));x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 left,right,up,down:bool
 if angle<50||angle>310{if side==0{up=true}else if angle>310{left=true}else{right=true}}
 if angle>40&&angle<140{right=true}
 if angle>130&&angle<230{if side==1{down=true}else if angle>180{left=true}else{right=true}}
 if !left&&angle>220&&angle<320{left=true}
 attacking:=(side==0&&y>=6)||(side==1&&y<6)
 step:=attacking?i32(1):i32(2)
 tx,ty:=i8(a[0x8EA7]),i8(a[0x8EA8])
 if down||up {
  draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  ty=i8(i32(ty)+(down?-draw-step:draw+step))
 }else{
  first,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  second,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}}
  ty=i8(i32(ty)-first+second)
 }
 if left||right{
  draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  tx=i8(i32(tx)+(left?-draw-step:draw+step))
 }else{
  first,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
  second,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}}
  tx=i8(i32(tx)-first+second)
 }
 midpoint:=variant!=0
 if !midpoint{
  midpoint=true
  if a[p+0x10B]==0{draw,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}};midpoint=draw!=0}
  if (side==0&&y<2)||(side==1&&y>9){midpoint=false}
 }
 if midpoint{
  anchor_x:=i32(1)
  if !left{if right{anchor_x=7}else{draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}};anchor_x=draw==0?7:1}}
  anchor_y:=side==0?min(i32(10),i32(y)+3):max(i32(1),i32(y)-3)
  tx=i8((i32(tx)+anchor_x)/2);ty=i8((i32(ty)+anchor_y)/2)
 }
 a[p+0x2B]+=1
 s.loop_action_args={u32(u8(x)),u32(u8(y)),attacking?u32(92):u32(91),1,0,u32(u8(tx)),u32(u8(ty))}
 s.loop_lookup_args={u32(side),u32(u8(y)),u32(u8(ty)),0}
 previous:=s.loop_accept_caller;s.loop_accept_caller=0x006FAB59;defer{s.loop_accept_caller=previous}
 return loop_accept_prepare(s,table,p)
}
