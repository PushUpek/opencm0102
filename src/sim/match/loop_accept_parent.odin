package match
import g "../geometry"
import r "../random"
import n "../numeric"

// Continue 006FA250 after the real 006FAD40 return.
loop_accept_parent :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 if s.loop_action_observer!=nil&&s.loop_action_args[2]==11 {
  a:=s.fixture.arena[:]
  s.loop_action_observer(true,FIXTURE_BASE+u32(p),read_u32(a,0xF582),s.loop_action_args,s.loop_action_accepted,{a[0x8EA7],a[0x8EA8]})
 }
 if s.loop_accept_caller==0x006FAB59{return loop_selection_return(s,table,p)}
 a:=s.fixture.arena[:];args:=s.loop_action_args;side:=a[p+0x27];if side>1{return {subject=p}}
 if s.loop_action_accepted && args[2]!=0x36 {
  cell,lane:=i8(a[p+0x103]),s.loop_action_parent_lane
  // This measured path returns in 006EA760 before reading the outside record.
  // Other paths require that record and the complete shared-RNG adapter.
  early:=(side==0&&(lane<=cell||lane<i8(a[0x8EAF])))||(side==1&&(lane>=cell||lane>i8(a[0x8EB0])))
  if a[0x475A]!=0 || !early{
   s.loop_lookup_args={u32(side),u32(u8(cell)),u32(u8(lane)),0}
   if read_u32(a,0xFF324)<43{return {ok=true,subject=p,boundary=0x006CFD70}}
   distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
   other:=read_u32(a,0xF5B6);attribute:=i8(0)
   if other!=0{row,valid:=loop_record(a,other,0x2A);if !valid{return {subject=p}};attribute=i8(row[0x29])}
   source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
   lookup:=player_lookup(a,distances[:],{side=side,cell=cell,lane=lane,other_present=other!=0,other_byte=attribute},nil,&source);if !lookup.ok{return {subject=p}}
   s.loop_lookup_result=lookup.found?FIXTURE_BASE+lookup.player:0
   if lookup.found{
    q:=int(lookup.player)
    draw,draw_ok:=loop_boundary_state7_draw(s,table,q);if !draw_ok{return {subject=p}}
    if draw==0 {
     if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006FA329{return {ok=true,subject=p,boundary=0x006FA329}}
     // 006BB9A0 records phase 8 if the slot is free, then the accepted pass continues.
     _ = commentary_slot_write(a,0xFFFF,FIXTURE_BASE+u32(q),0,0,8,a[q+0x102],a[q+0x103],255,255)
    }else{
     s.loop_action_message={0x1F78,FIXTURE_BASE,u32(a[q+0x2E]),u32(side),255,255,0,1}
     if read_u32(a,0xFF324)<44{return {ok=true,subject=p,boundary=0x006FA3FB}}
     message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
     _,effect_ok:=boundary_state7_apply(a,a[q:q+STRIDE],side,i8(a[q+0x102]),i8(a[q+0x103]),read_u32(a,0xFF324)<45);if !effect_ok{return {subject=p}}
     a[p+1]-=1
     if read_u32(a,0xFF324)<45{return {ok=true,subject=p,boundary=0x006FA482}}
     return loop_dispatch_finish(s,p)
    }
   }
  }else{

  distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
  lookup:=player_lookup(a,distances[:],{side=side,cell=cell,lane=lane,other_present=read_u32(a,0xF5B6)!=0},nil)
  if !lookup.ok||lookup.found{return {subject=p}}
  }
 }
 if s.loop_action_accepted && a[0x8EB2]==0 && args[3]!=0 {
  put_u32(a,0xF57A,args[4]);a[0x8EAB]=side;a[0x8D46+int(side)]+=1
  if i8(a[0x8D46+int(side==0)])>0{a[0x8D46+int(side==0)]-=10}
  if args[4]!=0 {
   q,ok:=loop_record(a,args[4],STRIDE);if !ok{return {subject=p}}
   if q[0x2B]==0 {
    draw,valid:=r.bounded(&s.model.random,table,80,s.model.precision);if !valid{return {subject=p}}
    if i32(i8(q[0x105]))*i32(i8(q[0x107]))>draw{
     s.loop_nested_target=args[4]
     if read_u32(a,0xFF324)<64{return {ok=true,subject=int(args[4]-FIXTURE_BASE),boundary=0x007103E0}}
     if read_u32(a,0xFF324)<65{return {ok=true,subject=int(args[4]-FIXTURE_BASE),boundary=0x006FA3CF}}
     frame,cached,action_args:=s.loop_dispatch_frame,s.loop_dispatch_cached,s.loop_action_args
     nested:=loop_parent_nested_off_ball(s,table,int(args[4]-FIXTURE_BASE));if !nested.ok||nested.boundary!=0{return nested}
     s.loop_dispatch_frame=frame;s.loop_dispatch_cached=cached;s.loop_action_args=action_args
    }
   }
  }
 }
 if s.loop_accept_caller==0x00710C4F&&s.loop_checkpoint==0x00710C54{return {ok=true,subject=p,boundary=0x00710C54}}
 s.loop_return_source=FIXTURE_BASE+u32(p)
 if loop_action_checkpoint(s,0x007137DF){return {ok=true,subject=p,boundary=0x007137DF}}
 return loop_dispatch_finish(s,p)
}

// 006FA3D2 and 006FAC14 use the selected player's distance to the goal.
loop_boundary_state7_draw :: proc(s:^Match_State,table:[]i32,q:int)->(i32,bool) {
 a:=s.fixture.arena[:];pc:=s.model.precision
 distance,ok:=g.pitch_distance(i8(a[q+0x102]),i8(a[q+0x103]),4,a[q+0x27]==0?i8(11):i8(0));if !ok{return 0,false}
 raw,valid:=n.sb_f32(transmute(u32)distance);if !valid{return 0,false}
 squared:=n.sb_mul(raw,raw,pc)
 bound:=n.sb_ftol(n.sb_add(squared,squared,pc))
 return r.bounded(&s.model.random,table,bound,pc)
}

// A nested007103E0 completes its position chain before returning to006FA250.
loop_parent_nested_off_ball :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 reaction:=loop_off_ball(s,table,p);if !reaction.ok{return reaction}
 if reaction.boundary!=OFF_BALL_POSITION||s.loop_checkpoint==OFF_BALL_POSITION{return reaction}
 a:=s.fixture.arena[:];distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision,stop_before=s.loop_checkpoint}
 position:=position_chain(a,reaction.subject,distances[:],nil,&source);if !position.ok||position.fatal{return {subject=reaction.subject}}
 if position.state!=0{put_u16(a,reaction.subject+0x198,position.state)}
 reaction.boundary=position.boundary
 if reaction.boundary==0x006F09F0&&s.loop_checkpoint!=0x006F09F0{
  reaction=loop_run_direction(s,table,reaction.subject,position.x,position.y,position.direction_action);if !reaction.ok{return reaction}
 }
 if reaction.boundary==0&&position.direction_action==0x100{put_u16(a,p+0x198,0x100)}
 return reaction
}
