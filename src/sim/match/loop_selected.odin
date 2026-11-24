package match
import g "../geometry"
import n "../numeric"
import r "../random"

loop_selected_direction :: proc(s:^Match_State,table:[]i32,p:int,x,y:i8,action:i16,after:u16=0)->Loop_Off_Ball{
 result:=loop_run_direction(s,table,p,x,y,action)
 if result.ok && result.boundary==0 && after!=0 {put_u16(s.fixture.arena[:],p+0x198,after)}
 return result
}

loop_selected :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 if s.loop_selected_depth>=64{return {subject=p,boundary=0x00714D40}}
 s.loop_selected_depth+=1;defer {s.loop_selected_depth-=1}
 a:=s.fixture.arena[:];pc:=s.model.precision
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=pc,stop_before=s.loop_checkpoint}
 ball_x,ball_y:=i8(a[0x8EA7]),i8(a[0x8EA8]);side:=int(a[p+0x27]);if side>1{return {subject=p}}
 match_side:=i8(a[0x8EAE]);last:=read_u32(a,0xF57A)
 if match_side== -1 {
  if last==FIXTURE_BASE+u32(p) {
   draw,ok:=r.bounded(&s.model.random,table,20,pc);if !ok{return {subject=p}}
   if draw+i32(i8(a[p+0x107]))!=0{return loop_selected_direction(s,table,p,ball_x,ball_y,0x100,0x100)}
  }
  if last==0 {
   offside,ok:=offside_flag(a,0,p);if !ok{return {subject=p}}
   if offside!=0 && a[0x1C5]==0{return loop_selected_direction(s,table,p,ball_x,ball_y,0x100,0x100)}
  }
 }
 bit4,valid:=role_bits_byte(a,0,p);if !valid{return {subject=p}}
 _=bit4
 put_u16(a,p+0x198,0xFFFF)
 role:=role_query(a,0,p)
 if i8(a[0x8EA9])== -1 && match_side!= -1 {
  x,y,ok:=tactic_cell_for_player(a,0,p);if !ok{return {subject=p}}
  put_u16(a,p+0x198,0x68);m:=grid_move(a,p,i8(x),i8(y));return {ok=m.ok&&!m.fatal,subject=p}
 }
 draw,ok:=r.bounded(&s.model.random,table,25,pc);if !ok{return {subject=p}}
 product:=i32(i8(a[p+0x105]))*i32(i8(a[p+0x106]))*i32(i8(a[p+0x10A]))
 own_y:=i8(a[p+0x103])
 if product>draw && read_u32(a,0xF582)!=0 && role!=1 && ((side==0&&own_y<ball_y&&own_y<6)||(side==1&&own_y>ball_y&&own_y>5)){
  extreme:=side==0 ? 0xF59A : 0xF596;limit:=i8(side==0 ? 9 : -1)
  if pointer:=read_u32(a,extreme);pointer!=0 {record,good:=loop_record(a,pointer,STRIDE);if !good{return {subject=p}};limit=i8(record[0x103])}
  line:=i8(a[side==0 ? 0x8EB0 : 0x8EAF])
  if (side==0&&limit<=line)||(side==1&&limit>=line){
   delta:=side==0 ? i32(own_y)-i32(line) : i32(line)-i32(own_y)
   toward:=i8(i32(line)+(side==0 ? 2 : -2))
   if read_u32(a,0x9766+side*0x18E3)&0x400!=0 && delta<2 && delta> -2 {
    put_u16(a,p+0x198,0x7A);return loop_selected_direction(s,table,p,i8(a[p+0x102]),toward,-1)
   }
   value,good:=r.bounded(&s.model.random,table,100,pc);if !good{return {subject=p}}
   if i32(i8(a[p+0x106]))*i32(i8(a[p+0x10B]))>value && delta==1 && ((side==0&&limit+1<=line)||(side==1&&limit-1>=line)){
    put_u16(a,p+0x198,0x7A);return loop_selected_direction(s,table,p,i8(a[p+0x102]),toward,-1)
   }
  }
 }
 if role!=1 {
  enter:=match_side== -1
  carrier:=read_u32(a,0xF582)
  if !enter && carrier!=0 {
   other,good:=loop_record(a,carrier,STRIDE);if !good{return {subject=p}}
   if int(other[0x27])!=side {enter=lane_delta(a,0,i8(side==0),i8(other[0x103]))>=0}
  }
  if enter {
   same_last:=false
   if last!=0 {other,good:=loop_record(a,last,STRIDE);if !good{return {subject=p}};same_last=int(other[0x27])==side}
   if !same_last {
    offside,good:=offside_flag(a,0,p);if !good{return {subject=p}}
    if offside!=0{return loop_selected_direction(s,table,p,ball_x,ball_y,0x100,0x100)}
    if role&(0x200|0x100|0x400)!=0 && role&(8|16|32)!=0 {
     bound,bound_ok:=n.sb_f32(read_u32(a,p+0xDD));if !bound_ok{return {subject=p}}
     first,first_ok:=r.bounded(&s.model.random,table,n.sb_ftol(bound),pc);if !first_ok{return {subject=p}}
     distance,distance_ok:=g.pitch_distance(i8(a[p+0x102]),own_y,ball_x,ball_y);if !distance_ok{return {subject=p}}
     d,_:=n.sb_f32(transmute(u32)distance)
     second,second_ok:=r.bounded(&s.model.random,table,n.sb_ftol(n.sb_mul(d,n.sb_int(8),pc)),pc);if !second_ok{return {subject=p}}
     if second<first+i32(i8(a[p+0x10D])){return loop_selected_direction(s,table,p,ball_x,ball_y,0x100,0x100)}
    }
   }
  }
 }
 if s.loop_checkpoint==0x007153CF {return {ok=true,subject=p,boundary=0x007153CF}}
 return loop_selected_body(s,table,p,role,bit4&4!=0,ball_x,ball_y,&source)
}

loop_selected_target :: proc(s:^Match_State,p:int,source:^Match_Random_Source)->(i8,i8,bool){
 a:=s.fixture.arena[:];x,y,ok:=tactic_cell_resolve(a,p);if !ok{return 0,0,false}
 adjusted,valid:=role_adjust(a,p,x,nil,source);return i8(adjusted),i8(y),valid
}
loop_selected_minimum :: proc(a:[]u8,side:int,x,y:i8)->(f32,bool){
 candidates:[20]g.Distance_Candidate
 for &c,j in candidates {p:=PLAYERS+(side*20+j)*STRIDE;c={slot=i8(a[p+0x19]),tactical_word=role_query(a,0,p),busy=a[p+0x2B],x=i8(a[p+0x102]),y=i8(a[p+0x103])}}
 return g.minimum_candidate_distance(candidates,x,y,1)
}
loop_selected_body :: proc(s:^Match_State,table:[]i32,p:int,role:u16,bit4:bool,ball_x,ball_y:i8,source:^Match_Random_Source)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=int(a[p+0x27]);match_side:=i8(a[0x8EAE])
 own_x,own_y:=i8(a[p+0x102]),i8(a[p+0x103])
 if pointer:=read_u32(a,p+0x1AA);pointer!=0 {
  other,ok:=loop_record(a,pointer,STRIDE);if !ok{return {subject=p}}
  flags:=read_u32(a,0x9766+side*0x18E3)
  use_link:=flags&0x400==0 || read_u32(a,0xF582)==0 || (side==0&&own_y<6&&(i32(ball_y)-1<i32(own_y)||i8(a[0x8EAF])<=i8(other[0x103]))) || (side==1&&own_y>5&&(i32(own_y)<i32(ball_y)+1||i8(other[0x103])<=i8(a[0x8EB0])))
  if use_link{
   slot:=i8(other[0x19])
   if slot!= -5 && (slot< -3||slot>=0){
    put_u16(a,p+0x198,0x105)
    if a[p+0x105]!=0 && read_u32(a,0xF57A)==pointer{return loop_selected_direction(s,table,p,ball_x,ball_y,-1)}
    x,y:=i8(other[0x102]),i8(other[0x103])
    if !own_third(i8(side==0),y) && !bit4{
     draw,valid:=r.bounded(&s.model.random,table,21,pc);if !valid{return {subject=p}}
     value,valid_float:=n.sb_f32(read_u32(other,0xAD));if !valid_float{return {subject=p}}
     if n.sb_compare(value,n.sb_int(draw))<0{
      if side==0&&y>0{y-=1}else if side==1&&y<11{y+=1}
      if x<3&&x<8{x+=1}else if x>5&&x>0{x-=1}
     }
    }
    return loop_selected_direction(s,table,p,x,y,-1)
   }
   put_u32(a,p+0x1AA,0)
  }
 }
 target_x,target_y:=own_x,own_y
 near,follow:=false,false
 if match_side== -1 || role&1!=0 {
  x,y,ok:=loop_selected_target(s,p,source);if !ok{return {subject=p}};target_x,target_y=x,y
 }else{
  value,ok:=n.sb_f32(read_u32(a,p+0xE1));if !ok{return {subject=p}}
  draw,good:=r.bounded(&s.model.random,table,n.sb_ftol(n.sb_add(value,n.sb_f64(0x3FE0000000000000),pc)),pc);if !good{return {subject=p}}
  radius:=n.sb_int(0)
  if draw!=0{
   radius=n.sb_f64(0x3FF8000000000000)
   draw,good=r.bounded(&s.model.random,table,10,pc);if !good{return {subject=p}}
   if draw<i32(i8(a[p+0x10D])){radius=n.sb_f64(0x3FFFEB851EB851EC)}
   if a[p+0x106]==0{radius=n.action_direction_stored(n.sb_mul(radius,n.sb_f64(0x3FF547AE147AE148),pc))}
   if a[p+0x10A]==0{radius=n.action_direction_stored(n.sb_mul(radius,n.sb_f64(0x3FF547AE147AE148),pc))}
   draw,good=r.bounded(&s.model.random,table,150,pc);if !good{return {subject=p}}
   distance,valid:=n.sb_f32(read_u32(a,p+0x1A2));if !valid{return {subject=p}}
   if n.sb_compare(n.sb_int(draw+30),distance)<0{radius=n.sb_mul(radius,n.sb_f64(0x3FF547AE147AE148),pc)}
  }
  distance,ok_distance:=g.pitch_distance(own_x,own_y,ball_x,ball_y);if !ok_distance{return {subject=p}}
  d,_:=n.sb_f32(transmute(u32)distance)
  if n.sb_compare(radius,d)<=0{
   x,y,ok:=loop_selected_target(s,p,source);if !ok{return {subject=p}};target_x,target_y=x,y
  }else{
   bits,valid:=tactic_bits(a,0x91E2+side*TACTIC_FLAGS_STRIDE,i8(a[p+0x19]));if !valid{return {subject=p}}
   flags:=read_u32(a,0x9766+side*0x18E3)
   follow=bits&0x8000!=0 || (bits&0x2000!=0&&flags&0x100!=0)||flags&0x4000!=0
   if !follow && role&6==0{
    first,first_ok:=r.bounded(&s.model.random,table,i32(i8(a[0x8D46+int(side==0)])),pc)
    second,second_ok:=r.bounded(&s.model.random,table,25,pc);if !first_ok||!second_ok{return {subject=p}}
    if second<first{
     coarse,coarse_ok:=coarse_relation(a,p);if !coarse_ok{return {subject=p}};follow= !coarse
    }
   }
   if follow{target_x,target_y=ball_x,ball_y;near=true}else{
    x,y,ok:=loop_selected_target(s,p,source);if !ok{return {subject=p}};target_x,target_y=x,y
   }
  }
 }
 if role==1{
  if ball_x==own_x&&ball_y==own_y{
   if match_side!= -1 || i8(a[0x8EA9])>4 || a[0x1C5]!=0{return {ok=true,subject=p}}
   if !loop_turn(s,table,p,4,side==0 ? 11 : 0){return {subject=p}}
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006D6F70{return {ok=true,subject=p,boundary=0x006D6F70}}
   message:=loop_commentary_apply(s,table,p,{0x1F46,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
   if !set_carrier(a,p){return {subject=p}}
   put_u16(a,p+0x35,read_u16(a,p+0x35)+4);put_u16(a,p+0x198,0x103)
   return {ok=true,subject=p}
  }
  offside,valid:=offside_flag(a,0,p);if !valid{return {subject=p}}
  distance,distance_ok:=g.pitch_distance(own_x,own_y,ball_x,ball_y);if !distance_ok{return {subject=p}}
  if offside!=0 && distance<=1.5{
   filter:=g.commentary_gate_006cb960(i8(side),ball_x,ball_y)
   if filter && (match_side== -1||(a[p+0x106]==0&&a[p+0x10A]==0)){
    put_u16(a,p+0x198,0x103);return loop_selected_direction(s,table,p,ball_x,ball_y,0x100)
   }
   minimum,minimum_ok:=loop_selected_minimum(a,int(side==0),ball_x,ball_y);if !minimum_ok{return {subject=p}}
   if match_side!= -1 || (minimum<=2.5&&(a[p+0x106]!=0||a[p+0x10A]!=0)){
    put_u16(a,p+0x198,0x71);return loop_selected_direction(s,table,p,target_x,target_y,-1)
   }
   if ball_x<0||ball_x>8||ball_y<0||ball_y>11{return {ok=true,subject=p}}
   put_u16(a,p+0x198,0x103);return loop_selected_direction(s,table,p,ball_x,ball_y,0x100)
  }
  put_u16(a,p+0x198,0x71);return loop_selected_direction(s,table,p,target_x,target_y,-1)
 }
 if match_side!= -1 && g.position_box_target(u8(side),own_x,own_y) && g.commentary_gate_006cb960(i8(side),ball_x,ball_y){
  keeper,keeper_ok:=loop_keeper(a,side);if !keeper_ok{return {subject=p}}
  if keeper<0{return {subject=p}}
  //007159A9..59BE: NEG/SBB/AND yields0 for side0 and11 for side1.
  if i8(a[keeper+0x2B])>1{return loop_selected_direction(s,table,p,4,side==0 ? 0 : 11,-1,0x78)}
 }
 offset,offset_ok:=goal_side_offset(a,p);if !offset_ok{return {subject=p}}
 if offset>=0&&a[p+0x107]!=0{
  _,x,y,ok:=step_vertical(a,p,false);if !ok{return {subject=p}}
  return loop_selected_direction(s,table,p,x,y,-1,0x6B)
 }
 offside,offside_ok:=offside_flag(a,0,p);if !offside_ok{return {subject=p}}
 use_ball:=false
 if offside!=0 {
  if match_side!= -1 {use_ball=a[p+0x10D]!=0
  }else if (side==1&&own_y>5)||(side==0&&own_y<6){use_ball=true
  }else if a[p+0x10D]!=0 {
   distance,valid:=g.pitch_distance(ball_x,ball_y,target_x,target_y);if !valid{return {subject=p}}
   use_ball=distance<2
  }
 }
 if use_ball && ball_x>=0&&ball_x<=8&&ball_y>=0&&ball_y<=11{
  if ball_x!=own_x||ball_y!=own_y{
   put_u16(a,p+0x198,0x100);return loop_selected_direction(s,table,p,ball_x,ball_y,0x100)
  }
  if match_side== -1 && i8(a[0x8EA9])<5 && a[0x1C5]==0{
   put_u16(a,p+0x35,u16(i32(i16(read_u16(a,p+0x35)))+4));put_u16(a,p+0x198,0x100)
   if !loop_turn(s,table,p,4,side==0 ? 11 : 0){return {subject=p}}
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006D6F70{return {ok=true,subject=p,boundary=0x006D6F70}}
   special:=a[0x1CD]!=0&&own_x>=3&&own_x<=5&&((side==0&&own_y>=10)||(side==1&&own_y<=1))
   message:=loop_commentary_apply(s,table,p,{special?u32(0x2113):u32(0x1F46),FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
   if !set_carrier(a,p){return {subject=p}}
   return {ok=true,subject=p}
  }
  put_u16(a,p+0x198,0x104);return {ok=true,subject=p}
 }
 if !use_ball{
  if g.position_box_target(u8(side),own_x,own_y) && a[p+0x10A]!=0{
   cell,valid:=grid_cell(a,0,own_x,own_y);if !valid{return {subject=p}}
   if a[cell+0x58+int(side==0)]!=0 && a[cell+0x58+side]==1{put_u16(a,p+0x198,0x104);return {ok=true,subject=p}}
  }
  if target_x==own_x&&target_y==own_y {put_u16(a,p+0x198,follow ? 0x100 : 0x76);return {ok=true,subject=p}}
  put_u16(a,p+0x198,follow ? 0x100 : 0x68)
 }else{put_u16(a,p+0x198,near ? 0x100 : 0x68)}
 return loop_selected_direction(s,table,p,target_x,target_y,0x100)
}
