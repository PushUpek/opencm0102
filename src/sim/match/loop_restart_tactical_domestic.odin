package match
import n "../numeric"

// 006DF460 continuation for typed domestic graph captures (capability 113).
// Aggregate fixtures and unsorted/rank-power tables remain explicit boundaries.
loop_restart_tactical_domestic :: proc(s:^Match_State,team:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=int(a[team+0x18]);c:=s.loop_rating_context
 if side>1{return {}}
 if pc!=.Bits_53{return {ok=true,boundary=0x006DF7E4}}
 own,ok:=loop_record(a,read_u32(a,team+0x2F),0x82);other,good:=loop_record(a,read_u32(a,team+0x33),0x82);if !ok||!good{return {}}
 if c[2]!=0||c[3]!=0||c[4]!=0{return {ok=true,boundary=0x006DF7E4}}
 count_delta:=s.loop_restart_count_delta
 minute:=i32(i16(read_u16(a,0x8ED0)))/11
 if minute<0||minute>(read_u32(a,0xFF324)>=135?95:60){return {ok=true,boundary=0x006DF7E4}}
 
 // Carry the stored local_10 reloaded after both 006CBBB0 calls.
 value:=n.sb_f64(s.loop_restart_factor);one:=n.sb_int(1)
 own_status,other_status:=i8(a[0x1AD+side]),i8(a[0x1AD+int(side==0)])
 if i32(i8(c[0]))+i32(i8(c[1]))==0&&own_status<other_status {
  scale:=n.sb_add(n.sb_mul(n.sb_int(minute),n.sb_f64(0x3F8E9131ABF0B767),pc),n.sb_f64(0x3FF4000000000000),pc)
  value=n.sb_mul(scale,value,pc)
 }else if i32(i8(c[0]))+i32(i8(c[1]))==0&&other_status<own_status{value=n.sb_mul(value,n.sb_f64(0x3FE8000000000000),pc)}
 value=n.sb_mul(n.sb_sub(one,n.sb_mul(n.sb_int(i32(i8(c[0]))-i32(i8(c[1]))),n.sb_f64(0x3FB999999999999A),pc),pc),value,pc)
 if read_u32(own,0x53)==read_u32(other,0x53){
  domestic,boundary,valid:=loop_restart_domestic_factor(s,team,value);if !valid{if boundary==0{return {}};return {ok=true,boundary=boundary}};value=domestic
 }else{value=n.sb_mul(value,n.sb_f64(0x3FECCCCCCCCCCCCD),pc)}
 goals:=i32(i8(c[0]))+i32(i8(c[1]));difference:=i32(i8(c[0]))-i32(i8(c[1]))
 if goals>=7{value=n.sb_mul(value,n.sb_f64(0x3FEA666666666666),pc)}else if goals>4{value=n.sb_mul(value,n.sb_f64(0x3FEC000000000000),pc)}
 own_club,other_club:=i32(i16(read_u16(own,0x80))),i32(i16(read_u16(other,0x80)))
 if own_status<0||other_status<0{return {ok=true,boundary=0x006DF7E4}}
 if (own_status!=0||count_delta<0)&&((other_club>7500&&other_club-own_club>2000)||(other_club>8500&&other_club-own_club>750)||(other_club>8000&&difference>1))&&(difference>=0||difference> -2&&read_u16(a,0x8ED4)==495){
  value=n.sb_mul(value,n.sb_f64(0x3FD3333333333333),pc)
 }
 if own_status==0{value=n.sb_mul(n.sb_sub(one,n.sb_mul(n.sb_int(difference),n.sb_f64(0x3FB999999999999A),pc),pc),value,pc)}else{
  scale:=n.sb_sub(n.sb_f64(0x3FEEF1A9FBE76C8B),n.sb_mul(n.sb_int(i32(own_status)+difference*2),n.sb_f64(0x3FB126E978D4FDF4),pc),pc)
  value=n.sb_mul(scale,value,pc)
 }
 // 006DFCB5: chasing sides and unrestricted level-score home sides advance;
 // leaders and level-score away sides reduce the rating after minute 30.
 if (difference<0||difference==0&&side==0&&own_status==0)&&minute>30 {
  scale:=n.sb_mul(n.sb_int(minute),n.sb_f64(0x3FA1111111111111),pc)
  value=n.sb_mul(value,scale,pc)
 }else if (difference>0||difference==0&&side==1)&&minute>30 {
  scale,valid:=n.sb_div(n.sb_int(30),n.sb_int(minute),pc);if !valid{return {}}
  value=n.sb_mul(value,scale,pc)
 }
 if difference< -2&&difference> -6{value=n.sb_mul(n.sb_sub(n.sb_f64(0x3FF028F5C28F5C29),n.sb_mul(n.sb_int(-difference),n.sb_f64(0x3FC999999999999A),pc),pc),value,pc)}
 value=n.sb_f64(n.action_direction_double_bits(value))
 // Equal active counts admit the original score-dependent rating floors.
 if (count_delta>0||goals<5&&count_delta>=0&&difference==0&&i16(read_u16(other,0x80))<i16(read_u16(own,0x80)))&&n.sb_compare(value,one)<=0{value=one}
 if goals<4&&count_delta>=0&&difference>=2&&other_club<own_club&&n.sb_compare(value,n.sb_f64(0x3FF2666666666666))<=0{value=n.sb_f64(0x3FF2666666666666)}
 s.loop_restart_manager_value=n.action_direction_double_bits(value)
 if s.loop_checkpoint==0x006DFE06&&(!s.loop_checkpoint_restart_team1||team!=0x9032){return {ok=true,boundary=0x006DFE06}}
 if manager:=read_u32(a,team+0x1F);manager!=0&&count_delta>=0 {
  record,valid:=loop_record(a,manager,34);if !valid{return {}}
  field:=i32(i8(record[0xE]))
  manager_value,manager_ok:=n.restart_manager(n.action_direction_double_bits(value),field)
  if !manager_ok{return {ok=true,boundary=0x006DFE41}}
  value=n.sb_f64(manager_value)
 }
 s.loop_restart_manager_value=n.action_direction_double_bits(value)
 if s.loop_checkpoint==0x006DFEA4&&(!s.loop_checkpoint_restart_team1||team!=0x9032){return {ok=true,boundary=0x006DFEA4}}
 if (other_club>7500||count_delta<0)&&own_status!=0&&abs(difference)<2&&(difference>=0||minute<75||goals>3) {
  cap:=n.sb_f64(n.action_direction_double_bits(n.sb_add(n.sb_mul(n.sb_int(minute),n.sb_f64(0x3F9D41D41D41D41D),pc),n.sb_f64(0x3FC999999999999A),pc)))
  if n.sb_compare(value,cap)>=0{value=cap}
 }
 if c[0]>1&&c[1]>1&&minute<goals*10{value=n.sb_mul(value,n.sb_f64(0x3FD3333333333333),pc)}
 s.loop_restart_tactical_value=n.action_direction_double_bits(value)
 if read_u16(a,0x8ED4)==990&&difference== -1&&n.sb_compare(n.sb_int(minute),n.sb_sub(n.sb_int(85),n.sb_mul(value,n.sb_int(10),pc),pc))>0{
  put_u32(a,0x476A+side*4,0x41200000);s.loop_restart_tactical_result=1;return {ok=true,boundary=0x006C56C6}
 }
 if minute>30 {
  // 006E0078: with a level score, retain or select the attacking style
  // once the clock exceeds the threshold set by the tactical rating.
  threshold:=n.sb_sub(n.sb_int(82),n.sb_mul(value,n.sb_int(10),pc),pc)
  if goals<5&&difference==0&&read_u16(a,0x8ED4)==990&&n.sb_compare(n.sb_int(minute),threshold)>0&&
     (n.sb_compare(value,one)>0||a[0x1AB+side]==1) {
   put_u32(a,0x476A+side*4,0x41200000)
   s.loop_restart_tactical_result=1
   return {ok=true,boundary=0x006C56C6}
  }
  // 006E00DB..006E012A: lead-dependent defensive threshold.
  if own_status!=0&&difference>1&&n.sb_compare(value,n.sb_f64(0x3FF6666666666666))<0{value=n.sb_f64(0x3FC999999999999A)}
  ratio,valid:=n.sb_div(n.sb_int(10),value,pc)
  if difference>3&&n.sb_compare(value,one)>0||difference>=0&&valid&&n.sb_compare(ratio,n.sb_int((difference+1)*(difference+1)))<0 {
   other_club,known:=loop_record(a,read_u32(a,team+0x33),0xBF);if !known{return {}}
   own_token:=read_u32(a,team+0x2F)
   if own_token!=read_u32(other_club,0xB3)&&own_token!=read_u32(other_club,0xB7)&&own_token!=read_u32(other_club,0xBB) {
    put_u32(a,0x476A+side*4,0xBF800000)
    s.loop_restart_tactical_result=5
    return {ok=true,boundary=0x006C56C6}
   }
  }
 }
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
