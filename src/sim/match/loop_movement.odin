package match
import g "../geometry"
import n "../numeric"
import r "../random"

loop_movement_prefix :: proc(s:^Match_State,table:[]i32,p:int,x,y:i8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision
 current_x,current_y:=i8(a[p+0x102]),i8(a[p+0x103])
 carrier:=read_u32(a,0xF582)==FIXTURE_BASE+u32(p)
 if !carrier {
  dx,dy:=i8(u8(x)-u8(current_x)),i8(u8(y)-u8(current_y))
  facing:=false
  if dx!=0 || dy!=0 {
   index:=int(dx)*24+int(dy)+203
   if !s.angles_known || index<0 || index>=407 {return {subject=p}}
   target,current:=s.model.angles[index],i16(read_u16(a,p+0x19A))
   if current==target {facing=true}else{
    threshold:=i16(n.sb_ftol(n.sb_add(n.sb_mul(n.sb_int(i32(i8(a[p+0x10C]))),n.sb_f64(0x4002000000000000),pc),n.sb_int(45),pc)))
    delta:=i16(abs(i32(current)-i32(target)))
    if delta>180 {delta=i16(360-i32(delta))}
    facing=delta<threshold
   }
  }
  if !facing && a[p+0x10C]==0 && a[p+0x10A]==0 && a[p+0x105]==0 {
   info,info_ok:=loop_record(a,read_u32(a,p+0x6D),70);if !info_ok {return {subject=p}}
   input:=g.Action_Carrier_Angle_Input{from={current_x,current_y},to={x,y},info30=i8(info[0x30]),info3b=i8(info[0x3B]),angles=s.model.angles,random=s.model.random,precision=pc}
   copy(input.player[:],a[p:p+STRIDE])
   turn,turn_ok:=g.action_carrier_angle(input,table);if !turn_ok {return {subject=p}}
   copy(a[p:p+STRIDE],turn.player[:]);s.model.random=turn.random
   scan:=loop_scan_reactions(s,table,p);if !scan.ok || scan.boundary!=0 {return scan}
   put_u16(a,p+0x198,0x6F)
   return {ok=true,subject=p}
  }
 }
 next_x,next_y:=current_x,current_y
 for j in 0..<2 {
  if next_x<x {next_x+=1}else if next_x>x {next_x-=1}
  if next_y<y {next_y+=1}else if next_y>y {next_y-=1}
  if j==0 {
   if carrier {break}
   draw,ok:=r.bounded(&s.model.random,table,1000,pc);if !ok {return {subject=p}}
   skill:=i32(i8(a[p+0x104]));if skill*skill<=draw {break}
  }
 }
 s.loop_move={next_x,next_y}
 return {ok=true,subject=p,boundary=carrier ? 0x006F0CCF : 0x006F3A67}
}

@(private)
loop_stored :: proc(value:n.Shot_Binary)->(n.Shot_Binary,bool){
 bits,ok:=n.action_risk_store(value);if !ok {return {},false};return n.sb_f32(bits)
}
@(private)
loop_role_group :: proc(role:u16)->i32{
 for mask,j in ([6]u16{1,4,8,16,32,64}) {if role&mask!=0 {return i32(j)}}
 return 3
}
@(private)
loop_turn :: proc(s:^Match_State,table:[]i32,p:int,x,y:i8)->bool{
 a:=s.fixture.arena[:];info,ok:=loop_record(a,read_u32(a,p+0x6D),70);if !ok||!s.angles_known{return false}
 i:=g.Action_Carrier_Angle_Input{from={i8(a[p+0x102]),i8(a[p+0x103])},to={x,y},info30=i8(info[0x30]),info3b=i8(info[0x3B]),angles=s.model.angles,random=s.model.random,precision=s.model.precision}
 copy(i.player[:],a[p:p+STRIDE]);o,valid:=g.action_carrier_angle(i,table);if !valid{return false}
 copy(a[p:p+STRIDE],o.player[:]);s.model.random=o.random;return true
}

loop_movement_complete :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision
 old_x,old_y:=i8(a[p+0x102]),i8(a[p+0x103]);x,y:=s.loop_move[0],s.loop_move[1]
 // This caller publishes the carrier's ball position only after reactions.
 // The shared grid adapter updates it eagerly, so retain the incoming ball
 // across the inline grid move and let the existing carrier tail publish it.
 incoming_ball_x,incoming_ball_y:=a[0x8EA7],a[0x8EA8];was_carrier:=read_u32(a,0xF582)==FIXTURE_BASE+u32(p)
 move:=grid_move(a,p,x,y);if !move.ok||move.fatal{return {subject=p}}
 if was_carrier{a[0x8EA7]=incoming_ball_x;a[0x8EA8]=incoming_ball_y}
 side:=int(a[p+0x27]);if side>1{return {subject=p}}
 extreme_field:=side==0 ? 0xF596 : 0xF59A
 extreme_pointer:=read_u32(a,extreme_field)
 limit:=i8(side==1 ? 9 : -1)
 if extreme_pointer!=0 {
  record,ok:=loop_record(a,extreme_pointer,STRIDE);if !ok{return {subject=p}};limit=i8(record[0x103])
 }
 if (side==0 && y>limit)||(side==1&&y<limit){put_u32(a,extreme_field,FIXTURE_BASE+u32(p))}
 scan:=loop_scan_reactions(s,table,p);if !scan.ok||scan.boundary!=0{return scan}
 if i8(a[p+0x19])>=0 {
  weather:=u32(0x3F800000)
  switch a[1]{case 1:weather=0x3FB33333;case 2:weather=0x3F99999A;case 4,16:weather=0x3F866666;case 8:weather=0x3FB9999A;case 32:weather=0x3F933333;case 64:weather=0x3F8CCCCD}
  factor,_:=n.sb_f32(weather)
  if a[0x4756]==3||a[0x4756]==4{
   multiplier,_:=n.sb_f32(a[0x4756]==3 ? 0x3F866666 : 0x3F8CCCCD)
   valid:bool;factor,valid=loop_stored(n.sb_mul(factor,multiplier,pc));if !valid{return {subject=p}}
  }
  distance_index:=abs(int(y)-int(old_y))*9+abs(int(x)-int(old_x))
  //006F3D14..3D43 reads the position after nested reactions.
  if read_u32(a,0xFF324)>=138{distance_index=abs(int(i8(a[p+0x103]))-int(old_y))*9+abs(int(i8(a[p+0x102]))-int(old_x))}
  if distance_index>=len(g.DISTANCE_BITS){return {subject=p}}
  distances:=g.DISTANCE_BITS
  distance,valid:=n.sb_f32(distances[distance_index]);if !valid{return {subject=p}}
  fatigue,valid_fatigue:=n.sb_f32(read_u32(a,p+0xD5));if !valid_fatigue{return {subject=p}}
  term:=n.sb_add(n.sb_mul(fatigue,n.sb_f64(0x3FE0000000000000),pc),n.sb_int(15),pc)
  term=n.sb_add(n.sb_sub(n.sb_int(5),n.sb_mul(term,n.sb_f64(0x3FC5555555555555),pc),pc),n.sb_int(2),pc)
  amount,amount_ok:=loop_stored(n.sb_mul(n.sb_mul(term,distance,pc),factor,pc));if !amount_ok{return {subject=p}}
  first,second:=role_query(a,0,p),role_query_secondary(a,0,p)
  if first!=second{
   base:=n.sb_f64(0x3FF3333333333333)
   if abs(loop_role_group(first)-loop_role_group(second))>1 {base=n.sb_f64(0x3FF4000000000000)
   }else if (first|second)&4!=0 {base=n.sb_f64(0x3FF2666666666666)}
   term=n.sb_sub(base,n.sb_mul(fatigue,n.sb_f64(0x3F747AE147AE147B),pc),pc)
   amount,amount_ok=loop_stored(n.sb_mul(term,amount,pc));if !amount_ok{return {subject=p}}
  }
  bits,bits_ok:=tactic_bits(a,0x91E2+side*TACTIC_FLAGS_STRIDE,i8(a[p+0x19]));if !bits_ok{return {subject=p}}
  if bits&0x8000!=0 || (bits&0x2000!=0 && read_u32(a,0x9766+side*0x18E3)&0x100!=0){
   term=n.sb_sub(n.sb_f64(0x3FF8CCCCCCCCCCCD),n.sb_mul(fatigue,n.sb_f64(0x3F9999999999999A),pc),pc)
   amount,amount_ok=loop_stored(n.sb_mul(term,amount,pc));if !amount_ok{return {subject=p}}
  }
  amount_bits,store_ok:=n.action_risk_store(amount);if !store_ok{return {subject=p}}
  result,effect_ok:=n.action_selection_effect(read_u32(a,p+0x4D),read_u32(a,p+0xD5),amount_bits,-1,pc);if !effect_ok{return {subject=p}}
  put_u32(a,p+0x4D,result)
 }
 pointer:=FIXTURE_BASE+u32(p);last:=read_u32(a,0xF57A)
 if read_u32(a,0xF582)==pointer {
  a[0x8EA7]=u8(x);a[0x8EA8]=u8(y)
  if x<0||x>8{return loop_follow_ball(s,table,p,i8(side))}
  if y<0||y>11{return {ok=true,subject=p,boundary=0x006CD490}}
  // 006F41BA and the side-0 branch return before the facing adjustment.
  return {ok=true,subject=p}
 }
 if i8(a[0x8EA9])<5 && a[0x1C5]==0 && i8(a[0x8EAE])== -1 && a[0x8EA7]==u8(x) && a[0x8EA8]==u8(y) && last!=pointer && read_u32(a,0xF576)!=pointer {
  if last==0 {
   if !loop_turn(s,table,p,4,side==0 ? 11 : 0){return {subject=p}}
   special:=a[0x1CD]!=0&&x>=3&&x<=5&&((side==0&&y>=10)||(side==1&&y<=1))
   s.loop_action_message={special?u32(0x2113):u32(0x1F46),FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
   if s.loop_checkpoint==0x006D6F70{return {ok=true,subject=p,boundary=0x006D6F70}}
   if s.loop_checkpoint==0x006F40D9{return {ok=true,subject=p,boundary=0x006F40D9}}
   message:=loop_commentary_apply(s,table,p,s.loop_action_message)
   if !message.ok||message.boundary!=0{return message}
   a[0x8EA9]=0
   if !set_carrier(a,p){return {subject=p}}
   put_u16(a,p+0x35,read_u16(a,p+0x35)+4)
  }
  if last!=0 {
   other,ok:=loop_record(a,last,STRIDE);if !ok{return {subject=p}}
   if int(other[0x27])!=side{
    mode:=read_u32(a,0xFF324)
    if mode<102{return {ok=true,subject=p,boundary=0x006D6F70}}
    s.loop_action_message={0x1F60,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
    if mode==102{return {ok=true,subject=p,boundary=0x006F402E}}
    message:=loop_commentary_apply(s,table,p,s.loop_action_message)
    if !message.ok||message.boundary!=0{return message}
    if !set_carrier(a,p){return {subject=p}}
    put_u16(a,p+0x35,read_u16(a,p+0x35)+28)
   }
  }
 }
 if read_u32(a,0xF582)==pointer{return {ok=true,subject=p}}
 last_side:=-1
 if last!=0 {other,ok:=loop_record(a,last,STRIDE);if !ok{return {subject=p}};last_side=int(i8(other[0x27]))}
 match_side:=int(i8(a[0x8EAE]));ball_y:=int(i8(a[0x8EA8]));target_y:int
 if side==0 {
  if match_side==1 {target_y=ball_y+int(y)
  }else if last!=pointer && (match_side==0 || last_side==0) {target_y=ball_y+11+int(y)
  }else if last!=pointer && int(y)<6 {target_y=ball_y+int(y)
  }else{target_y=ball_y+11+int(y)}
 }else{
  if match_side==0 {target_y=ball_y+11+int(y)
  }else if last!=pointer && match_side!=side && last_side!=side && y>5 {target_y=ball_y+11+int(y)
  }else{target_y=ball_y+int(y)}
 }
 target_x:=(int(i8(a[0x8EA7]))+4+int(x))/3
 if !loop_turn(s,table,p,i8(target_x),i8(target_y/3)){return {subject=p}}
 return {ok=true,subject=p}
}


loop_run_direction :: proc(s:^Match_State,table:[]i32,p:int,x,y:i8,action:i16)->Loop_Off_Ball{
 checkpoint:=s.loop_checkpoint
 if s.loop_checkpoint_caller==0x006FB512&&checkpoint==0x006CFFBE{checkpoint=0}
 if checkpoint==0x006F09F0 {return {ok=true,subject=p,boundary=checkpoint}}
 result:=loop_direction_prefix(s,table,p,x,y,action)
 if !result.ok{return result}
 if result.boundary==0x006CFE10 && checkpoint!=0x006CFE10 {
  severity,ok:=g.action_severity_prefix(s.model.random,table,s.model.precision);if !ok{return {subject=p,boundary=0x006CFE10}}
  s.loop_severity=severity;s.model.random=severity.random;result.boundary=0x006CFEBB
  if checkpoint!=0x006CFEBB{
   represented,valid:=loop_first_risk(s,table,p);if !valid{return {subject=p,boundary=0x006CFEBB}}
   if represented {
    result.boundary=0x006CFFBE
    if checkpoint!=0x006CFFBE {
     boundary,ok:=loop_single_action(s,table,p);if !ok{return {subject=p,boundary=0x006D0107}}
     result.boundary=boundary
    }
   }
  }
 }
 if result.boundary==0x006F0B11 && checkpoint!=0x006F0B11 {result=loop_movement_prefix(s,table,p,x,y)}
 if result.boundary==0x006F0CCF && checkpoint!=0x006F0CCF {result=loop_carrier_score(s,table,p,action)}
 if result.boundary==0x006F3A67 && checkpoint!=0x006F3A67 {result=loop_movement_complete(s,table,p)}
 return result
}
