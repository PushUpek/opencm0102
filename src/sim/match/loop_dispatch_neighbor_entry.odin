package match
import g "../geometry"
import n "../numeric"

// 0071217D..00712292. The following neighbor call uses flags 2/3, which have
// a separate contract from the already verified 0/4/12 implementations.
loop_dispatch_neighbor_entry :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];frame:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);pc:=s.model.precision
 nearest,ok:=n.sb_f32(read_u32(frame,0x60));if !ok{return {subject=p}}
 if role_query(a,0,p)==1||g.position_box_target(side,x,y){
  value:=n.sb_sub(n.sb_mul(nearest,n.sb_int(500),pc),n.sb_int(1200),pc)
  put_u32(frame,0x44,read_u32(frame,0x44)+transmute(u32)n.sb_ftol(value))
 }else{
  attr,valid:=n.sb_f32(read_u32(a,p+0x95));if !valid{return {subject=p}}
  value:=n.sb_add(n.sb_sub(attr,n.sb_int(20),pc),n.sb_mul(nearest,n.sb_f64(0x401E000000000000),pc),pc)
  value=n.sb_mul(value,n.sb_int(120),pc)
  put_u32(frame,0x14,read_u32(frame,0x14)+transmute(u32)n.sb_ftol(value))
 }
 if !((y==(side==0?i8(11):i8(0)))&&x>=3&&x<=5){
  target_y:=side==0?i8(11):i8(0);index:=int(target_y)-int(y)+(4-int(x))*24
  if index< -203||index>203{return {subject=p}}
  angle,valid:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=target_y},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index+203],mode=0,output_present=false,random=s.model.random,precision=pc},table)
  if !valid{return {subject=p}};s.model.random=angle.random
  if !angle.accepted&&!g.position_half(side,y){put_u32(frame,0x14,read_u32(frame,0x14)+2000-read_u32(frame,0x30))}
 }
 return {ok=true,subject=p}
}

loop_dispatch_neighbor :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];frame:=s.loop_dispatch_frame[:]
 st:=arena_state(a);cells:=arena_cells(a);if !st.ok||!cells.ok{return {subject=p}}
 aux,ok:=loop_record(a,read_u32(a,p+0x6D),70);if !ok{return {subject=p}}
 input:=g.Neighbor_Move_Input{previous={state=st.state,cells=cells.cells,subject_index=u8((p-PLAYERS)/STRIDE),incoming_x=frame[0x74],incoming_y=frame[0x36],flags=2+u8(frame[0x68]!=0),random=s.model.random,precision=s.model.precision},aux26=i8(aux[0x26]),angles=s.model.angles}
 copy(input.source[:],a[p:p+STRIDE])
 result,valid:=g.neighbor_choice_move(input,table);if !valid{return {subject=p}}
 s.loop_neighbor_trace=result
 frame[0x1F]=result.x;frame[0x35]=result.y;frame[0x43]=u8(result.accepted);s.model.random=result.random
 return {ok=true,subject=p}
}
