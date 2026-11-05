package match
import r "../random"
import g "../geometry"

// 006FA490: reached own-end branches, params (phase, 0).
// Other angle/position families and the acceptance suffix remain boundaries.
loop_selection_target :: proc(s:^Match_State,table:[]i32,p:int,phase:u8,variant:u8,caller:u32=0x00711F33)->Loop_Off_Ball {
 a:=s.fixture.arena[:];angle:=i16(read_u16(a,p+0x19A));x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if read_u32(a,0xFF324)>=41&&caller==0x007137AC&&phase==255&&variant==0&&a[p+0x27]==1&&y>9&&x>=2&&x<=6&&angle>=140&&angle<=220{return loop_selection_phase255(s,table,p)}
 mode:=read_u32(a,0xFF324)
 backward:=mode>=27&&caller==0x00711F33&&angle>=181||mode>=110&&caller==0x007137AC&&angle>=140
 if backward&&phase==4&&variant==0&&a[p+0x27]==1&&y>=6&&y<=9&&x>=2&&x<=6&&angle<=220&&a[p+0x10B]!=0{return loop_selection_phase4_vertical(s,table,p)}
 if mode>=110&&caller==0x00711F33&&phase==4&&variant==0&&a[p+0x27]==0&&y>=2&&y<=5&&x>=2&&x<=6&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>=320&&angle<=359)){
  return loop_selection_phase4_vertical(s,table,p)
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
  return loop_selection_phase4_left(s,table,p)
 }
 side:=a[p+0x27]
 from_high_end:=side==1&&y>=10&&angle>=181&&angle<=220
 from_low_end:=mode>=110&&side==0&&y>=0&&y<2&&a[p+0x10B]!=0&&((angle>=0&&angle<=40)||(angle>319&&angle<=359))
 if caller!=0x00711F33||(!from_high_end&&!from_low_end)||x<2||x>6||phase==4||phase==255||variant!=0{return {ok=true,subject=p,boundary=0x006FA490}}
 dy,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
 first,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
 second,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}
 step:=from_low_end?dy+4:-dy-4
 tx,ty:=u8(i32(i8(a[0x8EA7]))-first+second),u8(i32(i8(a[0x8EA8]))+step)
 // At the own end the selector skips midpoint correction.
 a[p+0x2B]+=1
 s.loop_action_args={u32(u8(x)),u32(u8(y)),9,1,0,u32(tx),u32(ty)}
 s.loop_lookup_args={u32(a[p+0x27]),u32(a[p+0x103]),u32(ty),0}
 if s.loop_checkpoint==0x006FAB59&&!s.loop_checkpoint_selection_phase4{return {ok=true,subject=p,boundary=0x006FAB59}}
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

// Side 1 in the attacking half, with the leftward angle flag.
loop_selection_phase4_left :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 down,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 up,up_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !up_ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
 tx:=i8(a[0x8EA7])-i8(left)-1
 ty:=i8(a[0x8EA8])-i8(down)+i8(up)
 skip,skip_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !skip_ok{return {subject=p}}
 if skip!=0{
  tx=(1+tx)/2
  ty=(max(i8(1),i8(a[p+0x103])-3)+ty)/2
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
 if result.found{return {ok=true,subject=p,boundary=0x006FAB93}}
 if a[0x8EB2]==0&&(i8(a[0x8EA7])<0||i8(a[0x8EA7])>=9||i8(a[0x8EA8])<0||i8(a[0x8EA8])>=12){return {ok=true,subject=p,boundary=0x006FAC77}}
 return loop_dispatch_finish(s,p)
}

// Side0 phase4, angle181..220: flags12=1 and14=0. Its vertical
// jitter has two RNG(2) calls and its horizontal anchor is fixed at1.
loop_selection_phase4_side0 :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 down,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 up,up_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !up_ok{return {subject=p}}
 left,left_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !left_ok{return {subject=p}}
 ty:=i8(u8(i32(i8(a[0x8EA8]))-down+up));tx:=i8(u8(i32(i8(a[0x8EA7]))-left-1))
 anchor_y:=i32(10);for anchor_y-i32(i8(a[p+0x103]))>3{anchor_y-=1}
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
