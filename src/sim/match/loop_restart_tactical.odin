package match
import n "../numeric"

// Reached early, level-score, international-club paths through 006DF460.
// Other score/competition routes and manager inputs retain explicit boundaries.
loop_restart_tactical_simple :: proc(s:^Match_State,team:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=int(a[team+0x18]);c:=s.loop_rating_context
 if side>1{return {}}
 own,ok:=loop_record(a,read_u32(a,team+0x2F),0x82);other,good:=loop_record(a,read_u32(a,team+0x33),0x82);if !ok||!good{return {}}
 if c[0]!=0||c[1]!=0||c[2]!=0||c[3]!=0||c[4]!=0||s.loop_restart_count_delta!=0{return {ok=true,boundary=0x006DF7E4}}
 minute:=i32(i16(read_u16(a,0x8ED0)))/11
 if minute<0||minute>30{return {ok=true,boundary=0x006DF7E4}}
 if read_u32(own,0x53)==read_u32(other,0x53){return {ok=true,boundary=0x006DF8A0}}
 // Carry the stored local_10 reloaded after both 006CBBB0 calls.
 value:=n.sb_f64(s.loop_restart_factor);one:=n.sb_int(1)
 own_status,other_status:=i8(a[0x1AD+side]),i8(a[0x1AD+int(side==0)])
 if own_status<other_status {
  scale:=n.sb_add(n.sb_mul(n.sb_int(minute),n.sb_f64(0x3F8E9131ABF0B767),pc),n.sb_f64(0x3FF4000000000000),pc)
  value=n.sb_mul(scale,value,pc)
 }else if other_status<own_status{value=n.sb_mul(value,n.sb_f64(0x3FE8000000000000),pc)}
 value=n.sb_mul(n.sb_sub(one,n.sb_mul(n.sb_int(0),n.sb_f64(0x3FB999999999999A),pc),pc),value,pc)
 value=n.sb_mul(value,n.sb_f64(0x3FECCCCCCCCCCCCD),pc)
 own_club,other_club:=i32(i16(read_u16(own,0x80))),i32(i16(read_u16(other,0x80)))
 if own_status<0||other_status<0{return {ok=true,boundary=0x006DF7E4}}
 if own_status!=0&&((other_club>7500&&other_club-own_club>2000)||(other_club>8500&&other_club-own_club>750)){
  value=n.sb_mul(value,n.sb_f64(0x3FD3333333333333),pc)
 }
 if own_status!=0{
  scale:=n.sb_sub(n.sb_f64(0x3FEEF1A9FBE76C8B),n.sb_mul(n.sb_int(i32(own_status)),n.sb_f64(0x3FB126E978D4FDF4),pc),pc)
  value=n.sb_mul(scale,value,pc)
 }
 // Equal zero scores and minute<=30 leave both later multipliers at one.
 // Equal scores and equal active counts admit this rating floor.
 if i16(read_u16(other,0x80))<i16(read_u16(own,0x80))&&n.sb_compare(value,one)<=0{value=one}
 s.loop_restart_manager_value=n.action_direction_double_bits(value)
 if s.loop_checkpoint==0x006DFE06&&(!s.loop_checkpoint_restart_team1||team!=0x9032){return {ok=true,boundary=0x006DFE06}}
 if manager:=read_u32(a,team+0x1F);manager!=0 {
  record,valid:=loop_record(a,manager,34);if !valid{return {}}
  field:=i32(i8(record[0xE]))
  // The reached positive, integer square is used only in this threshold.
  // Other power inputs/precision modes retain an explicit boundary.
  if field!=9||pc!=.Bits_53{return {ok=true,boundary=0x006DFE41}}
  before:=n.action_direction_double_bits(value)
  scale:=n.sb_add(n.sb_mul(n.sb_int(field-10),n.sb_f64(0x3FB1111111111111),pc),one,pc)
  value=n.sb_f64(n.action_direction_double_bits(n.sb_mul(scale,value,pc)))
  square:=n.sb_int(field*field)
  if n.sb_compare(value,n.sb_mul(square,n.sb_f64(0x3F747AE147AE147B),pc))<0{
   value=n.sb_add(n.sb_mul(value,n.sb_f64(0x3FE0000000000000),pc),n.sb_mul(square,n.sb_f64(0x3F647AE147AE147B),pc),pc)
  }
  floor:=n.sb_f64(n.action_direction_double_bits(n.sb_sub(n.sb_f64(before),one,pc)))
  if n.sb_compare(value,floor)<0{value=floor}
 }
 s.loop_restart_manager_value=n.action_direction_double_bits(value)
 if s.loop_checkpoint==0x006DFEA4&&(!s.loop_checkpoint_restart_team1||team!=0x9032){return {ok=true,boundary=0x006DFEA4}}
 if other_club>7500&&own_status!=0 {
  cap:=n.sb_f64(n.action_direction_double_bits(n.sb_add(n.sb_mul(n.sb_int(minute),n.sb_f64(0x3F9D41D41D41D41D),pc),n.sb_f64(0x3FC999999999999A),pc)))
  if n.sb_compare(value,cap)>=0{value=cap}
 }
 s.loop_restart_tactical_value=n.action_direction_double_bits(value)
 if s.loop_checkpoint==0x006E019D{return {ok=true,boundary=0x006E019D}}
 previous,valid:=n.sb_f32(read_u32(a,0x476A+side*4));if !valid{return {}}
 delta:=n.sb_sub(value,previous,pc);delta.negative=false
 if a[0x8EA5]!=0&&n.sb_compare(delta,n.sb_f64(0x3FE0000000000000))<0{s.loop_restart_tactical_result=a[0x1AB+side]
 }else{
  bits,stored:=n.action_risk_store(value);if !stored{return {}};put_u32(a,0x476A+side*4,bits)
  if n.sb_compare(value,n.sb_f64(0x3FD3333333333333))<=0{s.loop_restart_tactical_result=4
  }else if n.sb_compare(value,n.sb_f64(0x3FE6666666666666))<0{s.loop_restart_tactical_result=3
  }else if n.sb_compare(value,n.sb_f64(0x3FF8000000000000))<=0{s.loop_restart_tactical_result=2}else{s.loop_restart_tactical_result=1}
 }
 return {ok=true,boundary=0x006C56C6}
}
