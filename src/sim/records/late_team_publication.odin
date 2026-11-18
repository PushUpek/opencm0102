package records
import n "../numeric"

//006D3610 then006D3DE0, ordinary non-national stage, raw non-NULL clubs.
//Manager output order is team+0/2/4 = info+A/8/C; club output is match+1D6.
Late_Team_Publication_Input :: struct {
 precision:n.Precision,
 score_bits:u32,
 fixture_id:i32,
 fixture40,stage,force_floor,side:u8,
 competition_strength,opposition_strength,club_strength:i16,
 manager_country,club_country,competition_country:u32,
 history_sum,history_count:u64,
 manager_present,manager_info_present:bool,
 manager_relation:[3]i16, // raw info+8/A/C
 previous_manager:[3]i16,
 previous_clubs:[2]i16,
 club_id,club_limit_235c,partition_2350:i32,
}
Late_Team_Publication_Result :: struct {manager:[3]i16,clubs:[2]i16}
late_team_publication :: proc(input:Late_Team_Publication_Input)->(out:Late_Team_Publication_Result,ok:bool){
 pc:=input.precision
 if pc!=.Bits_24&&pc!=.Bits_53&&pc!=.Bits_64||input.side>1||input.stage>=8{return {},false}
 if input.competition_strength<0||input.competition_strength>20||input.opposition_strength<0||input.opposition_strength>10000||input.club_strength<0||input.club_strength>10000{return {},false}
 if input.manager_present&&input.manager_info_present{for v in input.manager_relation{if v<0||v>10000{return {},false}}}
 if input.club_id<0||input.club_limit_235c<0||input.club_limit_235c>1000000||input.partition_2350<0||input.partition_2350>1000000||i64(input.club_id)>=i64(input.club_limit_235c)-2*i64(input.partition_2350){return {},false}
 for bits in ([2]u64{input.history_sum,input.history_count}){
  if bits>>63!=0||bits>>52&2047==2047||bits&0x7FFFFFFFFFFFFFFF!=0&&bits>>52&2047==0{return {},false}
 }
 score,valid:=n.sb_f32(input.score_bits);if !valid||n.sb_compare(score,n.sb_int(-1))<0||n.sb_compare(score,n.sb_int(12))>0{return {},false}
 base:=i32(input.competition_strength);if input.fixture_id== -2{base=5}else if input.fixture40!=0{base=(i32(input.opposition_strength)/500+base)/2};base=min(base,20)
 mean:=n.sb_f64(0x401B333333333333);count:=n.sb_f64(input.history_count)
 if count.mantissa!=0{mean=late_pub_div(n.sb_f64(input.history_sum),count,pc)}
 //At mean>=1, a nonzero PC64 gap near an f32 score is at least2^-63.
 //Its negative square stays normal binary32; smaller means remain explicit.
 if n.sb_compare(mean,n.sb_int(1))<0||n.sb_compare(mean,n.sb_int(10))>0{return {},false}

 related:=input.manager_country==input.club_country||input.manager_country==input.competition_country
 published:=[3]i32{i32(input.previous_manager[0]),i32(input.previous_manager[1]),i32(input.previous_manager[2])}
 if input.manager_present&&input.manager_info_present{
  old:=[3]i32{i32(input.manager_relation[0]),i32(input.manager_relation[1]),i32(input.manager_relation[2])}
  den:=[3]i32{max(22,old[0]/1000+16)-base,max(22,old[1]/1000+16)-base,202-10*base}
  if !related{den[0]=max(4,(den[0]+202-10*base)/2)}
  coefficient,ok:=n.sb_f32(0x3FA66666);assert(ok)
  gap:=late_pub_mul(late_pub_sub(score,mean,pc),coefficient,pc)
  delta:=late_pub_mul(late_pub_mul(gap,late_pub_add(late_pub_mul(n.sb_int(base),n.sb_f64(0x3FE0000000000000),pc),n.sb_int(5),pc),pc),n.sb_int(50),pc)
  floor:=i32(i16(n.sb_ftol(late_pub_div(late_pub_mul(n.sb_int(base*250),score,pc),mean,pc))))
  if gap.negative{floor=i32(i16(n.sb_ftol(late_pub_div(late_pub_mul(n.sb_int(floor),score,pc),mean,pc))))}
  provisional:[3]i32
  for j in 0..<3{
   value:=i32(i16(n.sb_ftol(late_pub_add(n.sb_int(old[j]),delta,pc))))
   if input.force_floor!=0{value=max(value,floor)}
   value=i32(i16(((den[j]-1)*old[j]+value)/den[j]))
   value=min(value,max(old[j],base*300+4000))
   factor:=late_pub_store32(late_pub_sub(n.sb_int(2),late_pub_mul(n.sb_int(old[j]),n.sb_f64(0x3F1A36E2EB1C432D),pc),pc),pc)
   low:=late_pub_sub(n.sb_int(old[j]),late_pub_mul(factor,n.sb_int(j==2?500:250),pc),pc)
   high:=late_pub_add(n.sb_int(old[j]),late_pub_mul(factor,n.sb_int(j==0?375:j==1?300:base*100),pc),pc)
   provisional[j]=i32(i16(n.sb_ftol(late_pub_maxb(low,late_pub_minb(n.sb_int(value),high,pc),pc))))
  }
  caps:=[3]i32{clamp(base*400/(related?1:2),5000,10000),clamp(base*400,5000,10000),clamp(base*400/2,3000,10000)}
  for j in 0..<3{provisional[j]=max(1,min(provisional[j],max(caps[j],old[j])))}
  published={provisional[1],provisional[0],provisional[2]}
 }
 old:=i32(i16(input.club_strength));gap:=late_pub_store32(late_pub_sub(score,mean,pc),pc)
 if gap.negative{abs:=gap;abs.negative=false;gap=late_pub_store32(late_pub_mul(abs,gap,pc),pc)}
 delta:=late_pub_mul(late_pub_mul(late_pub_add(late_pub_mul(n.sb_int(base),n.sb_f64(0x3FE0000000000000),pc),n.sb_int(5),pc),gap,pc),n.sb_int(50),pc)
 value:=i32(i16(n.sb_ftol(late_pub_add(n.sb_int(old),delta,pc))))
 if input.force_floor!=0{
  floor:=i32(i16(n.sb_ftol(late_pub_div(late_pub_mul(n.sb_int(base*250),score,pc),mean,pc))))
  if gap.negative{floor=i32(i16(n.sb_ftol(late_pub_div(late_pub_mul(n.sb_int(floor),score,pc),mean,pc))))}
  value=max(value,floor)
 }
 den:=202-10*base;value=i32(i16(((den-1)*old+value)/den));value=min(value,max(old,base*300+4000))
 radius:=late_pub_store32(late_pub_mul(n.sb_int(base*5),late_pub_sub(n.sb_int(2),late_pub_mul(n.sb_int(old),n.sb_f64(0x3F1A36E2EB1C432D),pc),pc),pc),pc)
 result:=late_pub_maxb(late_pub_sub(n.sb_int(old),radius,pc),late_pub_minb(n.sb_int(value),late_pub_add(n.sb_int(old),radius,pc),pc),pc)
 value=clamp(i32(i16(n.sb_ftol(result))),1,10000)
 clubs:=input.previous_clubs;clubs[input.side]=i16(value)
 return {{i16(published[0]),i16(published[1]),i16(published[2])},clubs},true
}
