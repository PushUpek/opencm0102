package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 0071353C reached shot rejection, then case 4 positioning at 007138EE.
loop_dispatch_direct :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);end:=side==0?i8(11):i8(0)
 gate :: proc(s:^Match_State,table:[]i32,p:int,x,y,end:i8)->(accepted,ok:bool){
  if y==end&&x>=3&&x<=5{return true,true}
  index:=203+(4-int(x))*24+int(end)-int(y);if index<0||index>=407{return false,false}
  a:=s.fixture.arena[:]
  result,valid:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=s.model.precision},table)
  if !valid{return false,false};s.model.random=result.random;return result.accepted,true
 }
 choice:=u8(s.loop_dispatch_rank)
 if choice==3 {
  accepted,ok:=gate(s,table,p,x,y,end);if !ok{return {subject=p}}
  if accepted {
   // 007135DB: phase 4 keeps shot choice 3 only below distance 2;
   // the central, attacking-half route then reaches the ordinary shot score.
   if read_u32(a,0xFF324)>=113&&a[0x8EA9]==4&&f[0x2BC]!=4&&x>=2&&x<=6&&!g.position_half(side,y)&&a[0x1A7]==0{
    distance,known:=n.sb_f32(read_u32(f,0x18));if !known{return {subject=p}}
    if n.sb_compare(distance,n.sb_int(2))<0{return loop_dispatch_shot_score(s,table,p,end)}
   }
   if read_u32(a,0xFF324)>=110&&a[0x8EA9]<4&&f[0x2BC]!=4&&x>=2&&x<=6&&!g.position_half(side,y)&&a[0x1A7]==0 {
    return loop_dispatch_shot_score(s,table,p,end)
   }
   // 0071366F: the phase-0 home winger tests shooting before the
   // nearest-opponent fallback. A successful roll retains choice 3.
   if read_u32(a,0xFF324)>=113&&side==0&&a[0x8EA9]==0&&y>=6&&(x<2||x>6){
    draw,valid:=r.bounded(&s.model.random,table,120,s.model.precision);if !valid{return {subject=p}}
    if i32(i8(a[p+0x109]))>=draw{
     if f[0x2BC]!=4&&a[0x1A7]==0{return loop_dispatch_shot_score(s,table,p,end)}
     return {ok=true,subject=p,boundary=0x0071373A}
    }
    if read_u32(a,0xFF324)>=135&&s.loop_checkpoint!=0x00713690{
     choice2,terminal,selection:=loop_dispatch_choice_7135db(s,table,p,winger_rejected=true)
     if terminal{
      if selection{return loop_selection_target(s,table,p,a[0x8EA9],0,0x00713722)}
      return {ok=true,subject=p,boundary=0x0071370E}
     }
     return loop_dispatch_route(s,table,p,choice2)
    }
    return {ok=true,subject=p,boundary=0x00713690}
   }
   if read_u32(a,0xFF324)>=110&&side==0&&a[0x8EA9]==1&&y>=6&&(x<2||x>6)&&f[0x2BC]!=4&&read_u32(f,0x58)==0 {
    nearest,known:=n.sb_f32(read_u32(f,0x60));if !known{return {subject=p}}
    if n.sb_compare(nearest,n.sb_f64(0x3FF8000000000000))<=0 {
     draw,valid:=r.bounded(&s.model.random,table,120,s.model.precision);if !valid{return {subject=p}}
     if i32(i8(a[p+0x109]))<draw{return loop_selection_target(s,table,p,1,0,0x00713722)}
     return {ok=true,subject=p,boundary=0x0071373A}
    }
   }
   // 00713690..007136A8: a shot considered from the player's own
   // half falls back to the teammate already held in frame+58.
   if read_u32(a,0xFF324)>=113&&a[0x8EA9]<4&&g.position_half(side,y)&&f[0x2BC]!=4&&read_u32(f,0x58)!=0 {
    s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|1)
    return loop_dispatch_action_call(s,table,p)
   }
   if read_u32(a,0xFF324)>=110&&side==1&&y>=6&&y<=9&&a[0x8EA9]<4&&f[0x2BC]!=4&&read_u32(f,0x58)==0 {
    nearest,known:=n.sb_f32(read_u32(f,0x60));if !known{return {subject=p}}
    if a[0x8EA9]==3||n.sb_compare(nearest,n.sb_f64(0x3FF8000000000000))<=0 {
     return loop_selection_target(s,table,p,a[0x8EA9],0,0x00713722)
    }
   }
   // 00713640/00713690: y-side entry into the frame+58 fallback; a held
   // teammate selects case 1 regardless of the phase counter.
   if (side==1&&y>=6)||(side==0&&y<6) {
    if f[0x2BC]!=4&&read_u32(f,0x58)!=0 {
     s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|1)
     return loop_dispatch_action_call(s,table,p)
    }
   }
   choice2,terminal,selection:=loop_dispatch_choice_7135db(s,table,p)
   if terminal{
    if selection&&read_u32(a,0xFF324)>=117&&s.loop_checkpoint==0&&read_u32(a,p+0x19E)!=0{return loop_selection_target(s,table,p,a[0x8EA9],0,0x00713722)}
    return {ok=true,subject=p,boundary=0x0071370E}
   }
   return loop_dispatch_route(s,table,p,choice2)
  }
  if a[0x8EA9]==3 {
   if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x007135A9{return {ok=true,subject=p,boundary=0x007135A9}}
   roll,valid:=r.bounded(&s.model.random,table,15,s.model.precision);if !valid{return {subject=p}}
   shoot:=false
   if i32(i8(a[p+0x109]))>roll{
    distance,known:=n.sb_f32(read_u32(f,0x18));if !known{return {subject=p}}
    shoot=n.sb_compare(distance,n.sb_f64(0x4000CCCCCCCCCCCD))<0
   }
   if shoot {
    if f[0x2BC]!=4&&x>=2&&x<=6&&!g.position_half(side,y)&&a[0x1A7]==0{return loop_dispatch_shot_score(s,table,p,end)}
    return {ok=true,subject=p,boundary=0x007135DB}
   }
   choice=read_u16(a,p+0x198)==59||f[0x2BC]==4?u8(3):u8(2)
   if choice==3{return {ok=true,subject=p,boundary=0x007135DB}}
   s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|u32(choice))
  }else{choice=a[0x8EA9]==4?u8(1):u8(4)}
 }
 return loop_dispatch_route(s,table,p,choice)
}

// 00713C55/00713C83: code 3 reuses the action from the ranking pass.
loop_dispatch_shot_score :: proc(s:^Match_State,table:[]i32,p:int,end:i8) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:]
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 index:=203+(4-int(x))*24+int(end)-int(y)
 if !s.angles_known||index<0||index>=len(s.model.angles){return {subject=p}}
 keeper,known:=loop_keeper_input(a);if !known{return {subject=p}}
 input:=g.Shot_Selection_Input{
  players=keeper.players,tactics=keeper.tactics,cached=keeper.cached,subject=u8((p-PLAYERS)/STRIDE),
  action=f[0x88],message=read_u16(f,0x64),match_state=i8(a[0x8EA9]),target_angle=s.model.angles[index],random=s.model.random,precision=s.model.precision,
 }
 score,valid:=g.shot_score({selection=input,weather=i8(a[0x4756]),pitch=i8(a[1])},table)
 if !valid{return {subject=p}}
 loop_keeper_store(a,&score.selection.keeper)
 s.model.random=score.selection.random
 f[0x88]=score.selection.action;put_u16(f,0x64,score.selection.message)
 // 00713CAA: 006BBA80 resolves the pending commentary slot before 00702050;
 // its return value is argument 4 of 00702050.

 pending,known_pending:=loop_pending_event(s,table);if !known_pending{return {subject=p}}
 final_score := i32(score.score)
 if f[0x37]!=0 {
  // x86 truncates each half separately before adding the ranking score.
  final_score = final_score/2+i32(read_u32(f,0xA4))/2
 }
 return loop_dispatch_shot_commit(s,table,p,end,score.selection.action,final_score,pending)
}

Loop_Shot_Contest :: struct {
 score: i16,
 direction: u8,
 keeper: int,
 keeper_rating: i16,
 keeper_retry: bool,
 caller_flag: u8,
 pending_event: u8,
 distance_class: i8,
 assist_awarded: bool,
 high_pressure: bool,
 style: bool,
 keeper_out: u8,
}

// 00702050 through the directional penalty and the opposing keeper lookup.
loop_dispatch_shot_commit :: proc(s:^Match_State,table:[]i32,p:int,end:i8,action:u8,score:i32,pending:u8) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];pc:=s.model.precision
 side:=a[p+0x27];x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 distance,known:=g.pitch_distance(x,y,4,end);if !known{return {subject=p}}
 operand,known_operand:=n.sb_f32(transmute(u32)distance);if !known_operand{return {subject=p}}
 argument,valid_argument:=n.action_risk_store(n.sb_add(operand,n.sb_int(1),pc));if !valid_argument{return {subject=p}}
 aux,known_aux:=loop_record(a,read_u32(a,p+0x6D),70);if !known_aux{return {subject=p}}
 index:=203+(4-int(x))*24+int(end)-int(y)
 direction,valid:=g.action_direction({
  action=i16(i8(action)),source_x=x,source_y=y,target_x=4,target_y=end,
  current_angle=i16(read_u16(a,p+0x19A)),match_angle=i16(read_u16(a,0x8ED8)),table_angle=s.model.angles[index],
  argument=argument,field=read_u32(a,p+0xE5),state=a[p+0x2C],attribute_30=i8(aux[0x30]),attribute_3b=i8(aux[0x3B]),precision=pc,
 })
 if !valid{return {subject=p}}
 a[0x8D4E]=side
 put_u16(a,0x8D4C,u16(i16(read_u16(a,0x8ED0))/11))
 put_u16(a,p+0x39,read_u16(a,p+0x39)-u16(direction.output/2))
 penalty,drawn:=r.bounded(&s.model.random,table,i32(direction.output),pc);if !drawn{return {subject=p}}
 score_after:=score-penalty
 assist_awarded:=false
 // 00702299: the award block only runs for the delivered code 1; the clean
 // save re-entry (00704AE4) passes 1, the outer call carries the pending code.
 if pending==1&&read_u32(a,0xF5AA)==FIXTURE_BASE+u32(p)&&read_u32(a,0xF5A6)!=0 {
  previous:=read_u16(a,p+0x198)
  if previous!=17&&previous!=18&&(i16(read_u16(a,p+0x29))> -100||i16(score_after)>100) {
   assist_awarded=true
   helper,ok:=loop_record(a,read_u32(a,0xF5A6),STRIDE);if !ok{return {subject=p}}
   previous_action:=read_u16(helper,0x198)
   if previous_action!=0x34&&previous_action!=0x37 {
    helper[3]+=1
    put_u16(helper,0x35,read_u16(helper,0x35)+u16(i16(read_u16(a,p+0x29))/3+225))
    put_u32(a,0x4782,read_u32(a,0x4782)+275)
   }
  }
 }
 keeper,known_keeper:=loop_keeper(a,int(side==0));if !known_keeper{return {subject=p}}
 // 00713C9A leaves the old frame+78 value on the stack across 006BBA80;
 // it becomes argument 5 of 00702050 (its low byte is read at 00703596).
 //00702180..007021B1: F32 distance, x87 scale/add, signed low byte,
 // then integer truncation to a multiple of five.
 scaled:=n.sb_add(n.sb_mul(operand,n.sb_int(9),pc),n.sb_f64(0x4004000000000000),pc)
 distance_class:=i8(i32(i8(n.sb_ftol(scaled)))/5*5)
 contest:=Loop_Shot_Contest{score=i16(score_after),direction=direction.value,caller_flag=u8(read_u32(s.loop_dispatch_frame[:],0x78)),pending_event=pending,distance_class=distance_class,assist_awarded=assist_awarded,high_pressure=read_i32(a,0x4786)>=1680}
 return loop_dispatch_keeper_response(s,table,p,keeper,action,&contest)
}

// 0070238E..0070241B, with the reached goal-line branch of 00700420.
loop_dispatch_keeper_response :: proc(s:^Match_State,table:[]i32,p,keeper:int,action:u8,shot:^Loop_Shot_Contest) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];pc:=s.model.precision
 style:=false
 switch action {
 case 0x16,0x39:
 case 0x17,0x1A,0x1B:style=true
 case 0x18,0x19,0x1C:
  value,ok:=r.bounded(&s.model.random,table,3,pc);if !ok{return {subject=p}}
  style=value!=0
 case 0x3A:
  value,ok:=r.bounded(&s.model.random,table,4,pc);if !ok{return {subject=p}}
  style=value==0
 case:
  value,ok:=r.bounded(&s.model.random,table,2,pc);if !ok{return {subject=p}}
  style=value!=0
 }
 shot.style=style
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 kx,ky:=i8(a[keeper+0x102]),i8(a[keeper+0x103])
 keeper_side:=a[keeper+0x27]
 //007004AF..007004C7 returns AX0 with both output flags clear.
 if read_u32(a,0xFF324)>=135&&(i8(a[keeper+0x2B])>1||read_u32(a,keeper+0x19E)==0||role_query(a,0,keeper)!=1){
  return loop_dispatch_keeper_after_rating(s,table,p,keeper,shot,action,0)
 }
 off_line:=ky!=0&&ky!=11
 if i8(a[keeper+0x2B])>1||role_query(a,0,keeper)!=1||action==0x33||action==0x1A||action==0x1B||
    (off_line&&(read_u32(a,0xFF324)<157||action!=3))||!g.position_box_target(keeper_side,kx,ky)||
    (keeper_side==0&&ky>y)||(keeper_side==1&&ky<y){return {ok=true,subject=p,boundary=0x00700420}}
 if x!=kx||y!=ky {
  end:=keeper_side==0?i8(0):i8(11)
  goal_index:=203+(4-int(x))*24+int(end)-int(y)
  keeper_index:=203+(int(kx)-int(x))*24+int(ky)-int(y)
  if goal_index<0||goal_index>=len(s.model.angles)||keeper_index<0||keeper_index>=len(s.model.angles){return {subject=p}}
  goal,known_goal:=g.pitch_distance(x,y,4,end)
  reference,known_reference:=g.pitch_distance(kx,ky,x,end)
  if !known_goal||!known_reference{return {subject=p}}
  if !pass_validity({choice_angle=i32(s.model.angles[goal_index]),player_angle=i32(s.model.angles[keeper_index]),
     field_10c=i8(a[keeper+0x10C]),path_distance=goal,table_distance=reference}){
   if read_u32(a,0xFF324)<157||s.loop_checkpoint==0x00700583 {return {ok=true,subject=p,boundary=0x00700583}}
   shot.keeper_out=2
   result,step:=loop_keeper_response_rating(s,table,p,keeper,style,&shot.keeper_retry,false)
   if !step.ok||step.boundary!=0{return step}
   return loop_dispatch_keeper_after_rating(s,table,p,keeper,shot,action,result)
  }
 }
 if off_line {
  result,step:=loop_keeper_response_rating(s,table,p,keeper,style,&shot.keeper_retry,true,-150,false)
  if !step.ok||step.boundary!=0{return step}
  return loop_dispatch_keeper_after_rating(s,table,p,keeper,shot,action,result)
 }
 return loop_dispatch_keeper_rating(s,table,p,keeper,style,shot,action)
}

// 007008AB..00700B88, reached first-response branch.
loop_dispatch_keeper_rating :: proc(s:^Match_State,table:[]i32,p,keeper:int,style:bool,shot:^Loop_Shot_Contest,action:u8) -> Loop_Off_Ball {

 result,step:=loop_keeper_response_rating(s,table,p,keeper,style,&shot.keeper_retry)
 if !step.ok||step.boundary!=0{return step}
 return loop_dispatch_keeper_after_rating(s,table,p,keeper,shot,action,result)
}

loop_dispatch_keeper_after_rating :: proc(s:^Match_State,table:[]i32,p,keeper:int,shot:^Loop_Shot_Contest,action:u8,result:i16)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 // 0070242D/0070243A only derive the two keeper flags from this rating.
 // Keep the rating for the later keeper suffix and honor an explicit stop.
 if result>375&&!shot.keeper_retry&&s.loop_checkpoint==0x0070242D{return {ok=true,subject=p,boundary=0x0070242D}}
 if action==0x33||action==0x35&&read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x00702498}}
 shot.keeper=keeper
 shot.keeper_rating=result
 if read_u32(a,0xFF324)>=113&&(a[0x8EA9]==4||action==0x35){
  // 00702445 jumps over 006C87E0 and clears EDI. The risk call still
  // executes with a null second player before the no-defender suffix.
  s.loop_receive_selected={}
  risk:=loop_pair_risk(s,table,p,s.loop_receive_selected,0x6D)
  if !risk.ok||risk.boundary!=0{return risk}
  return loop_shot_without_defender(s,table,p,shot^)
 }
 return loop_receive_selector(s,table,p,shot)
}

// Shared00700420 response. Capability135 owns the retry and output flag;
// callers without that flag retain the explicit boundary. No native rating input.
loop_keeper_response_rating :: proc(s:^Match_State,table:[]i32,p,keeper:int,style:bool,retry:^bool=nil,covers:bool=true,ability_delta:i32=0,apply_dist_bonus:bool=true)->(i16,Loop_Off_Ball){
 a:=s.fixture.arena[:];pc:=s.model.precision
 variance:=i32(i16(read_u16(a,keeper+0x168+int(style)*2)))
 ability:=i32(i16(variance+220+ability_delta))
 reflex:=i32(i16(read_u16(a,keeper+0x3B)))
 reflex_draw,ok:=r.bounded(&s.model.random,table,reflex,pc);if !ok{return 0,{subject=p}}
 baseline,known_baseline:=r.bounded(&s.model.random,table,285,pc);if !known_baseline{return 0,{subject=p}}
 rating:i32
 if reflex_draw>baseline {
  bound:=n.sb_ftol(n.sb_mul(n.sb_int(ability),n.sb_f64(0x3FE6666666666666),pc))
  roll,valid:=r.bounded(&s.model.random,table,bound,pc);if !valid{return 0,{subject=p}}
  // The RNG argument occupies the stack slot: 007008EF overwrites the
  // local at +28, while +2C retains the original variance attribute.
  rating,_=n.shot_keeper_rating_boost(i16(ability),roll,pc)
 }else{
  roll,valid:=r.bounded(&s.model.random,table,ability,pc);if !valid{return 0,{subject=p}}
  rating=roll
 }
 if !covers {rating-=200}
 //00700460 indexes the table by absolute deltas. A ball just beyond the
 //goal line is a valid input; the general on-pitch coordinate gate is stricter.
 dx:=abs(int(i8(a[keeper+0x102]))-int(i8(a[0x8EA7])))
 dy:=abs(int(i8(a[keeper+0x103]))-int(i8(a[0x8EA8])))
 if dx>8||dy>11{return 0,{subject=p}}
 distances:=g.DISTANCE_BITS;distance:=transmute(f32)distances[dy*9+dx]
 if covers&&apply_dist_bonus&&f64(distance)>2.1 {
  rating+=10-n.sb_ftol(n.sb_mul(n.sb_int(reflex),n.sb_f64(0xBFD6666666666666),pc))
 }
 trait,known_trait:=n.sb_f32(read_u32(a,keeper+0xD1));if !known_trait{return 0,{subject=p}}
 bound:=n.sb_ftol(n.sb_add(n.sb_add(n.sb_add(trait,trait,pc),n.sb_int(i32(a[keeper+0xF])),pc),n.sb_int(10),pc))
 first,known_first:=r.bounded(&s.model.random,table,bound,pc);if !known_first{return 0,{subject=p}}
 distance_value,valid_distance:=n.sb_f32(transmute(u32)distance);if !valid_distance{return 0,{subject=p}}
 intensity:=n.sb_int(i32(i8(a[0x8EAA])))
 bound=n.sb_ftol(n.sb_mul(n.sb_mul(n.sb_sub(n.sb_int(2),distance_value,pc),intensity,pc),n.sb_int(10),pc))
 second,known_second:=r.bounded(&s.model.random,table,bound,pc);if !known_second{return 0,{subject=p}}
 if first<=second{
  if read_u32(a,0xFF324)<135||retry==nil||s.loop_checkpoint==0x00700ADF{return 0,{ok=true,subject=p,boundary=0x00700ADF}}
  retry^=true
  again,again_ok:=r.bounded(&s.model.random,table,reflex,pc);if !again_ok{return 0,{subject=p}}
  baseline,base_ok:=r.bounded(&s.model.random,table,285,pc);if !base_ok{return 0,{subject=p}}
  if again>baseline{
   bound:=n.sb_ftol(n.sb_mul(n.sb_int(i32(i16(rating))),n.sb_f64(0x3FE6666666666666),pc))
   roll,valid:=r.bounded(&s.model.random,table,bound,pc);if !valid{return 0,{subject=p}}
   rating,_=n.shot_keeper_rating_boost(i16(rating),roll,pc)
  }else{
   roll,valid:=r.bounded(&s.model.random,table,i32(i16(rating)),pc);if !valid{return 0,{subject=p}};rating=roll
  }
 }
 result:=n.shot_keeper_rating_finish(i16(rating),i16(variance),pc)
 return result,{ok=true,subject=p}
}

// 0071396F..00713A8E, including the zero-109 choice of dribble/selection.
loop_dispatch_direct_target :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 if f[0x43]==0&&f[0x2BC]!=4&&a[p+0x109]==0{
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x00713989{return {ok=true,subject=p,boundary=0x00713989}}
  draw,ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok{return {subject=p}}
  end:=side==0?i8(11):i8(0)
  if draw==0||g.angle_box_test(side,i8(a[p+0x102]),i8(a[p+0x103]),4,end){
   put_u16(a,p+0x198,9)
   if read_u32(a,p+0x19E)==0{return {ok=true,subject=p,boundary=0x007139E0}}
   return loop_selection_target(s,table,p,a[0x8EA9],0,0x007137AC)
  }
  return loop_dribble(s,table,p)
 }
 tx,ty:=clamp(i8(f[0x1F]),i8(0),i8(8)),clamp(i8(f[0x35]),i8(0),i8(11))
 f[0x3C]=u8(tx);f[0x38]=u8(ty)
 x:=i8(a[p+0x102]);turn_x,turn_y:=tx,ty
 if (side==0&&tx>=x)||(side==1&&tx<=x){turn_x=i8((int(tx)+4)/2);turn_y=i8(int(ty)/2)+(side==0?i8(6):i8(0))}
 if !loop_turn(s,table,p,turn_x,turn_y){return {subject=p}}
 if s.loop_checkpoint==0x00713A8E||read_u32(a,0xFF324)<5{return {ok=true,subject=p,boundary=0x00713A8E}}
 if a[0x1A7]!=0{
  s.loop_action_message={0x1F44,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
  if read_u32(a,0xFF324)<69{return {ok=true,subject=p,boundary=0x00713AC8}}
  s.loop_receiver_notice_source=FIXTURE_BASE+u32(p)
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
  put_u16(a,p+0x35,read_u16(a,p+0x35)+25)
  if read_u32(a,0xFF324)<70{return {ok=true,subject=p,boundary=0x00713AD2}}
 }
 // Nonzero goal/assist and mode arguments need their own carrier context.
 prior:=read_u16(a,p+0x198);action:=prior==17||prior==18?i16(18):i16(17)
 notice:=a[0x1A7]!=0&&read_u32(a,0xFF324)>=70
 s.loop_carrier_args={FIXTURE_BASE+u32(p),u32(u8(tx)),u32(u8(ty)),u32(u16(action)),u32(f[0x68]),u32(f[0x2BC])}
 if notice&&read_u32(a,0xFF324)<71{return {ok=true,subject=p,boundary=action==17?u32(0x00713B82):u32(0x00713BB0)}}
 if (f[0x68]!=0||f[0x2BC]!=0)&&read_u32(a,0xFF324)<156{return {ok=true,subject=p,boundary=action==17?u32(0x00713B82):u32(0x00713BB0)}}
 if action==17&&f[0x68]!=0&&read_u32(a,0xF5AA)==FIXTURE_BASE+u32(p)&&read_u32(a,0xF5A6)!=0&&i16(read_u16(a,p+0x29))>-100 {
  if helper,h_ok:=loop_record(a,read_u32(a,0xF5A6),STRIDE);h_ok {
   h_act:=read_u16(helper,0x198)
   if h_act!=0x34&&h_act!=0x37 {
    helper[3]+=1
    put_u16(helper,0x35,read_u16(helper,0x35)+u16(i16(read_u16(a,p+0x29))/3+275))
    put_u32(a,0x4782,read_u32(a,0x4782)+275)
   }
  }
 }
 clear_args:=read_u32(a,0xFF324)>=156;defer if clear_args {s.loop_carrier_args={}}
 scoped:=s.loop_carrier_scoped;s.loop_carrier_scoped=true;defer {s.loop_carrier_scoped=scoped}
 saved_notice:=s.loop_notice_carrier_active;s.loop_notice_carrier_active=notice;defer {s.loop_notice_carrier_active=saved_notice}
 result:=loop_run_direction(s,table,p,tx,ty,action);if !result.ok||result.boundary!=0{return result}
 if read_u32(a,0xFF324)==89&&s.loop_carrier_event_completed{return {ok=true,subject=p,boundary=0x00713B87}}
 if read_u32(a,0xFF324)==80&&s.loop_carrier_return_completed{return {ok=true,subject=p,boundary=0x00713BB5}}
 put_u16(a,p+0x198,u16(action))
 return loop_dispatch_finish(s,p)
}
// 0071373A switch: routes the computed choice to the same case bodies as
// the fall-through path.
@(private)
loop_dispatch_route :: proc(s:^Match_State,table:[]i32,p:int,choice:u8) -> Loop_Off_Ball {
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);end:=side==0?i8(11):i8(0)
 gate :: proc(s:^Match_State,table:[]i32,p:int,x,y,end:i8)->(accepted,ok:bool){
  if y==end&&x>=3&&x<=5{return true,true}
  index:=203+(4-int(x))*24+int(end)-int(y);if index<0||index>=407{return false,false}
  a:=s.fixture.arena[:]
  result,valid:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=s.model.precision},table)
  if !valid{return false,false};s.model.random=result.random;return result.accepted,true
 }
 // 00713777: a chosen teammate routes case 1 to 007137B1; the executor
 // acceptance draws the energy bound then 0x29/2+0x19C minus that draw.
 if choice==1&&read_u32(f,0x58)!=0 {
  //007137B1 calls006FA250 with the selected teammate. The historical
  // partial stub below describes a different executor's score prefix.
  if read_u32(a,0xFF324)>=117&&s.loop_checkpoint==0{return loop_dispatch_action_call(s,table,p)}
  energy,en_ok:=n.sb_f32(read_u32(a,p+0x4D));if !en_ok{return {subject=p}}
  missing:=i64(10000-i32(i16(n.sb_ftol(energy))))
  bound1:=i32((missing*missing*0x14F8B589)>>44)
  first,d1_ok:=r.bounded(&s.model.random,table,bound1,s.model.precision);if !d1_ok{return {subject=p}}
  action:=i32(read_u32(f,0x8C))
  if action==0x35{return {ok=true,subject=p,boundary=0x007014C7}}
  base:=i16(i16(read_u16(a,p+0x29))/2+i16(read_u16(a,p+0x19C)))
  put_u16(a,p+0x39,u16(i32(base)-first))
  _,d2_ok:=r.bounded(&s.model.random,table,first,s.model.precision);if !d2_ok{return {subject=p}}
  return {ok=true,subject=p,boundary=0x00701502}
 }
 if choice==2&&read_u32(a,0xFF324)>=29{return loop_dribble(s,table,p)}
 if choice==1&&read_u32(a,0xFF324)>=112&&s.loop_checkpoint!=0x00713769{
  // 007135A9 rejection in phase 4 selects dispatcher case 1.
  s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|1)
  return loop_dispatch_action_call(s,table,p)
 }
 // 00713BC3: case 3 either finishes the dispatch (phase 4) or runs the
 // independent shot helper 00700BD0 and commits the result through 00702050.
 if choice==3 {
  if f[0x2BC]==4{return loop_dispatch_finish(s,p)}
  return loop_dispatch_shot_score(s,table,p,end)
 }
 if choice!=4{return {ok=true,subject=p,boundary=0x00713769}}
 if a[0x8EA9]==4||a[0x8EA9]==255{return {ok=true,subject=p,boundary=0x00713639}}
 s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|4)
 if f[0x5F]!=0{return {ok=true,subject=p,boundary=0x007137EC}}
 accepted,ok:=gate(s,table,p,x,y,end);if !ok{return {subject=p}}
 if accepted||(f[0x43]!=0&&f[0x2BC]!=4){
  if s.loop_checkpoint==0x0071396F||read_u32(a,0xFF324)<4{return {ok=true,subject=p,boundary=0x0071396F}}
  return loop_dispatch_direct_target(s,table,p)
 }
 target:=max(i8(0),y-3);if side==0{target=min(i8(11),y+3)}
 if !loop_turn(s,table,p,4,target){return {subject=p}}
 result:=loop_run_direction(s,table,p,x,y,15)
 if !result.ok||result.boundary!=0{return result}
 if s.loop_checkpoint==0x00713961{return {ok=true,subject=p,boundary=0x00713961}}
 put_u16(a,p+0x198,15)
 return loop_dispatch_finish(s,p)
}

// 007135DB/00713640: the choice (bl) before the 0071373A switch. The
// terminal case is the unported 0071370E call into 006FA490.
@(private)
loop_dispatch_choice_7135db :: proc(s:^Match_State,table:[]i32,p:int,winger_rejected:bool=false) -> (choice:u8,terminal:bool,selection:bool) {
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 side:=a[p+0x27];x:=i8(a[p+0x102]);y:=i8(a[p+0x103])
 choice=3
 cl:=a[0x8EA9]
 distance,dok:=n.sb_f32(read_u32(f,0x18));if !dok{return 0,true,false}
 // 007135EC/007135F0: FCOMP compares against the double 2.0 at 00968950,
 // not against zero. A player closer than two cells keeps case 3.
 if cl==4&&n.sb_compare(distance,n.sb_int(2))>=0 {choice=1}
 else if cl==0xFF {choice=1}
 else {
  keep:=false
  own_half:=(side==1&&y>=6)||(side==0&&y<6)
  if own_half {keep=false} else if x>=2&&x<=6 {keep=true}
  //0071364E/0071365B jump directly to the fallback in the own half;
  // they do not enter the winger's RNG120 trial at0071367B.
  if !keep&&!winger_rejected&&!(own_half&&read_u32(a,0xFF324)>=117) {
   bob:=i32(i8(a[p+0x109]))
   draw,ok:=r.bounded(&s.model.random,table,120,pc);if !ok{return 0,true,false}
   if bob>=draw{keep=true}
  }
  if !keep {
   if f[0x2BC]==4 {keep=true} else if read_u32(f,0x58)!=0 {choice=1;keep=true} else {
    match:=read_u32(a,p+0x19E)
    if match!=0&&i8(a[0x8EA9])>=3 {return 0,true,true}
    distance2,ok2:=n.sb_f32(read_u32(f,0x60));if !ok2{return 0,true,false}
    // 007136C0/007136C4: FCOMP qword [00968940] compares with 1.5.
    if n.sb_compare(distance2,n.sb_f64(0x3FF8000000000000))<=0 {return 0,true,true}
    if read_u16(a,p+0x198)==2 {choice=4} else {
     value,okv:=n.sb_f32(read_u32(a,p+0x95));if !okv{return 0,true,false}
     bound:=i32(n.sb_ftol(value))
     first,okf:=r.bounded(&s.model.random,table,bound,pc);if !okf{return 0,true,false}
     bob:=i32(i8(a[p+0x109]))
     second,oks:=r.bounded(&s.model.random,table,50,pc);if !oks{return 0,true,false}
     if first+bob<second {choice=2} else {choice=4}
    }
   }
  }
 }
 if read_u16(a,p+0x198)==0x3B {choice=3}
 if f[0x2BC]==4&&(choice==1||choice==2||f[0x43]==0) {choice=3}
 return choice,false,false
}
