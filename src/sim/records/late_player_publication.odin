package records
import n "../numeric"
import r "../random"

// Raw parameters for the non-national, ordinary-stage006D26B0 path.
// Output flag pointer is non-NULL; its007172D0 attribute effect is included.
// Link lookup accepts early NULL or raw first/second links matching the club.
// Alias fallback remains unsupported; no selected helper answer is accepted.
Late_Player_Publication_Input :: struct {
 precision:n.Precision,
 random:r.State,
 score_bits:u32,
 fixture_id:i32,
 fixture40,stage,force_floor:u8,
 competition_strength,opposition_strength:i16,
 staff_country,club_country,competition_country:u32,
 relation9,relation11,relation13,potential:i16,
 temperament,attribute17:i8,
 activity:i16,
 history_sum,history_count:u64,
 man_of_match:u32,
 club_id,club_limit_235c,partition_2350:i32,
 world_pointer:u32,
 staff_id,staff_limit:i32,
 database_row_present:bool,
 database_row:[79]u8,
 quality_head:u32,
 league_inputs_present:bool,
 competition_id:i32,
 classification_ids:[9]i32,
 quality_records_present:[2]bool,
 quality_records:[2][80]u8,
 staff_age:i8,
 club_strength:i16,
}
Late_Player_Publication_Result :: struct {ratings:[3]i16,attribute17:i8,random:r.State}

late_player_publication :: proc(input:Late_Player_Publication_Input,table:[]i32)->(out:Late_Player_Publication_Result,ok:bool){
 pc:=input.precision
 if !r.valid(input.random,table,pc)||input.stage>=8||input.competition_strength<0||input.competition_strength>20||input.opposition_strength<0||input.opposition_strength>10000{return {},false}
 if input.relation9<0||input.relation9>10000||input.relation11<0||input.relation11>10000||input.relation13<0||input.relation13>10000||input.potential<0||input.potential>200||input.activity<0||input.activity>10000||input.temperament<0||input.temperament>20||input.attribute17<0||input.attribute17>20{return {},false}
 if input.club_limit_235c<0||input.club_limit_235c>1000000||input.partition_2350<0||input.partition_2350>1000000||i64(input.club_id)>=i64(input.club_limit_235c)-2*i64(input.partition_2350){return {},false}
 if input.fixture_id!= -2&&input.fixture40==0&&input.world_pointer!=0&&!input.league_inputs_present{return {},false}
 if input.history_sum>>63!=0||input.history_count>>63!=0||input.history_sum>>52&2047==2047||input.history_count>>52&2047==2047{return {},false}
 score,valid:=n.sb_f32(input.score_bits);if !valid||n.sb_compare(score,n.sb_int(0))<0||n.sb_compare(score,n.sb_int(10))>0{return {},false}
 base:=i32(input.competition_strength);if input.fixture_id== -2{base=5}else if input.fixture40!=0{base=(i32(input.opposition_strength)/500+i32(input.competition_strength))/2}else if input.world_pointer!=0{
  for id in input.classification_ids{if id==input.competition_id{base=max(base,15);break}}
 };base=min(base,20)
 //004CF5F0: out-of-range staff, a negative DB index, or index0 with a
 //NULL raw list head return before consulting a link. Other cases stay open.
 quality_kind: i32 = -1
 if base>10&&input.staff_id<input.staff_limit{
  if !input.database_row_present{return {},false}
  index:=transmute(i32)(u32(input.database_row[0])|u32(input.database_row[1])<<8|u32(input.database_row[2])<<16|u32(input.database_row[3])<<24)
  if index>=0&&input.quality_head+u32(index)*80!=0{
   if !input.quality_records_present[0]{return {},false}
   link:=input.quality_records[0]
   club:=transmute(i32)(u32(link[4])|u32(link[5])<<8|u32(link[6])<<16|u32(link[7])<<24)
   if club!=input.club_id{
    second:=transmute(i32)(u32(input.database_row[4])|u32(input.database_row[5])<<8|u32(input.database_row[6])<<16|u32(input.database_row[7])<<24)
    if second<0||input.quality_head+u32(second)*80==0||!input.quality_records_present[1]{return {},false}
    link=input.quality_records[1]
    club=transmute(i32)(u32(link[4])|u32(link[5])<<8|u32(link[6])<<16|u32(link[7])<<24)
    if club!=input.club_id{return {},false}
   }
   if input.staff_age<0||input.club_strength<0||input.club_strength>10000{return {},false}
   quality_kind=i32(link[0x4F]>>4)
  }
 }
 if input.history_count&0x7FFFFFFFFFFFFFFF!=0&&input.history_sum&0x7FFFFFFFFFFFFFFF==0{return {},false}
 for bits in ([2]u64{input.history_sum,input.history_count}){if bits&0x7FFFFFFFFFFFFFFF!=0&&bits>>52&2047==0{return {},false}}
 state:=r.State{input.random.crt,int(input.random.index),input.random.bias}

 mean:=n.sb_f64(0x401B333333333333);count:=n.sb_f64(input.history_count)
 if count.mantissa!=0{mean=late_pub_div(n.sb_f64(input.history_sum),count,pc)}
 if n.sb_compare(mean,n.sb_f64(0x3FE0000000000000))<0||n.sb_compare(mean,n.sb_int(10))>0{return {},false}
 old:=[3]i32{i32(i16(input.relation9)),i32(i16(input.relation11)),i32(i16(input.relation13))}
 related:=input.staff_country==input.club_country||input.staff_country==input.competition_country
 den:=[3]i32{max(22,old[0]/1000+16)-base,max(22,old[1]/1000+16)-base,202-10*base}
 if !related{den[0]=max(4,(den[0]+202-10*base)/2)}
 gap:=late_pub_sub(score,mean,pc)
 if gap.negative{abs:=gap;abs.negative=false;gap=late_pub_mul(abs,gap,pc)}
 delta:=late_pub_mul(late_pub_mul(gap,late_pub_add(late_pub_mul(n.sb_int(base),n.sb_f64(0x3FE0000000000000),pc),n.sb_int(5),pc),pc),n.sb_int(50),pc)
 provisional:[3]i32
 floor:=i32(i16(n.sb_ftol(late_pub_div(late_pub_mul(n.sb_int(base*250),score,pc),mean,pc))))
 if gap.negative{floor=i32(i16(n.sb_ftol(late_pub_div(late_pub_mul(n.sb_int(floor),score,pc),mean,pc))))}
 for j in 0..<3{
  v:=i32(i16(n.sb_ftol(late_pub_add(n.sb_int(old[j]),delta,pc))))
  if input.force_floor!=0{v=max(v,floor)}
  provisional[j]=i32(i16(((den[j]-1)*old[j]+v)/den[j]))
 }
 change:=provisional[1]-old[1]
 effect:=i32(i16(n.sb_ftol(late_pub_add(late_pub_mul(late_pub_add(score,n.sb_int(1),pc),n.sb_f64(0x3FE0000000000000),pc),late_pub_div(late_pub_mul(n.sb_int(change),n.sb_int(300),pc),n.sb_int(max(1,old[1])),pc),pc))))
 if effect>0{effect=i32(i16(late_pub_roll(&state,table,3,pc)+min(effect,change)))
 }else if effect<0{
  effect=i32(i16(n.sb_ftol(late_pub_sub(late_pub_store64(late_pub_maxb(n.sb_int(change),late_pub_mul(n.sb_int(effect),n.sb_f64(0x3FF8000000000000),pc),pc),pc),n.sb_int(late_pub_roll(&state,table,3,pc)),pc))))
 }
 if effect<0{effect=i32(i16(n.sb_ftol(late_pub_div(n.sb_int(effect),late_pub_mul(n.sb_int(late_pub_roll(&state,table,i32(i8(input.temperament)),pc)+1),n.sb_f64(0x3FD0000000000000),pc),pc))))}
 effect=late_pub_roll(&state,table,clamp(effect,-20,20),pc)
 // Original007172D0, including zero-delta early return and signed byte writes.
 original:=i32(i8(input.attribute17));activity:=i32(i16(input.activity));attr:=original
 if !(effect==0&&input.man_of_match==0xFFFFFFFF&&(activity<=7500||original>=10)){
  candidate:=i32(i8(original+effect))
  if effect>0&&original+effect>10{
   if late_pub_roll(&state,table,21,pc)<original+effect{candidate=i32(i8(late_pub_roll(&state,table,effect+1,pc)+original))}
  }else if effect<0&&original+effect<10{
   if late_pub_roll(&state,table,11,pc)>original+effect{candidate=i32(i8(late_pub_roll(&state,table,effect-1,pc)+original))}
  }
  if activity>=7500{
   minimum:=late_pub_store64(late_pub_sub(late_pub_mul(n.sb_int(activity),n.sb_f64(0x3F70624DD2F1A9FC),pc),n.sb_f64(0x4034800000000000),pc),pc)
   candidate=i32(i8(n.sb_ftol(late_pub_maxb(n.sb_int(candidate),minimum,pc))))
  }
  attr=clamp(candidate,1,20)
 }
 for j in 0..<3{
  value:=min(provisional[j],max(base*300+4000,old[j]))
  potential:=i32(i16(input.potential));lower:=(potential*5-(j==2?1000:375))*10;upper:=(potential*5+(j==2?125:250))*10
  value=i32(i16(clamp(value,lower,upper)))
  factor:=late_pub_store32(late_pub_sub(n.sb_int(2),late_pub_mul(n.sb_int(old[j]),n.sb_f64(0x3F1A36E2EB1C432D),pc),pc),pc)
  low:=late_pub_sub(n.sb_int(old[j]),late_pub_mul(factor,n.sb_int(j==2?500:250),pc),pc)
  high:=late_pub_add(n.sb_int(old[j]),late_pub_mul(factor,n.sb_int(j==0?375:j==1?300:base*100),pc),pc)
  result:=late_pub_maxb(low,late_pub_minb(n.sb_int(value),high,pc),pc)
  provisional[j]=i32(i16(n.sb_ftol(result)))
 }
 if quality_kind>=0{
  // Original00945FF0 receives (min(age,19)/19)^3 through a double
  // spill and restores caller precision before multiplication by0.5.
  x:=late_pub_store64(late_pub_mul(n.sb_int(min(i32(input.staff_age),19)),n.sb_f64(0x3FAAF286BCA1AF28),pc),pc)
  cube:=late_pub_mul(late_pub_mul(x,x,.Bits_53),x,.Bits_53)
  factor:=late_pub_store32(late_pub_mul(cube,n.sb_f64(0x3FE0000000000000),pc),pc)
  floor:i32
  if quality_kind>=1&&quality_kind<=5{
   value:=late_pub_mul(n.sb_int(i32(input.club_strength)),factor,pc)
   if quality_kind==1{value=late_pub_mul(value,n.sb_f64(0x3FF3333333333333),pc)}
   if quality_kind==2{value=late_pub_mul(value,n.sb_f64(0x3FF199999999999A),pc)}
   if quality_kind==4{value=late_pub_mul(value,n.sb_f64(0x3FE999999999999A),pc)}
   floor=i32(i16(n.sb_ftol(value)))
  }
  if provisional[1]<floor{provisional[1]=i32(i16(n.sb_ftol(late_pub_add(late_pub_mul(n.sb_int(provisional[1]),n.sb_f64(0x3FECCCCCCCCCCCCD),pc),late_pub_mul(n.sb_int(floor),n.sb_f64(0x3FB999999999999A),pc),pc))))}
 }
 for j in 0..<3{provisional[j]=clamp(provisional[j],1,10000)}
 return {{i16(provisional[1]),i16(provisional[0]),i16(provisional[2])},i8(attr),state},true
}

@(private) late_pub_add :: proc(a,b:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{return n.sb_add(a,b,pc)}
@(private) late_pub_sub :: proc(a,b:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{return n.sb_sub(a,b,pc)}
@(private) late_pub_mul :: proc(a,b:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{return n.sb_mul(a,b,pc)}
@(private) late_pub_div :: proc(a,b:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{v,ok:=n.sb_div(a,b,pc);assert(ok);return v}
@(private) late_pub_store32 :: proc(a:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{raw,ok:=n.action_risk_store(a);assert(ok);return n.action_target_reload(raw)}
@(private) late_pub_store64 :: proc(a:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{return n.sb_normal(u128(a.mantissa),a.exponent,a.negative,.Bits_53)}
@(private) late_pub_minb :: proc(a,b:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{return n.sb_compare(a,b)<0?a:b}
@(private) late_pub_maxb :: proc(a,b:n.Shot_Binary,pc:n.Precision)->n.Shot_Binary{return n.sb_compare(a,b)>0?a:b}
@(private) late_pub_roll :: proc(state:^r.State,table:[]i32,bound:i32,pc:n.Precision)->i32{value,ok:=r.bounded(state,table,bound,pc);assert(ok);return value}
