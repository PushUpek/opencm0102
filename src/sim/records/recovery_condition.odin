package records
import n "../numeric"

// 0062C590 with real0062C400 and the existing bounded0062C680 closure.
// Cold club/injury refresh remains unsupported; warm rows keep those paths.
recovery_condition_clubless :: proc(input:Recovery_Refresh_Input,injuries:[]u8,percent:bool)->(out:Recovery_Refresh_Result,value:i16,ok:bool){
 out.row=input.row;out.date_scratch=input.date_scratch
 if !input.record_present{return out,0,true}
 if input.id>=input.record_count{return out,percent?100:10000,true}
 if len(injuries)%48!=0{return out,0,false}
 token:u32
 out,token,ok=recovery_lookup_clubless(input,len(injuries)/48);if !ok{return out,0,false}
 state:=0
 if token!=0{
  row:=injuries[(int(token)-1)*48:][:48]
  from:[8]u8;copy(from[:],row[0x20:0x28])
  day,year,valid:=recovery_date_gap(input.current,from);if !valid{return out,0,false}
  recovery_put16(out.date_scratch[:],u16(day));recovery_put16(out.date_scratch[2:],year)
  elapsed:=i32(year)*365+i32(day)
  if elapsed<i32(i16(recovery_u16(row[0x2A:]))){state=2
  }else if elapsed<i32(i16(recovery_u16(row[0x28:]))){state=1}
 }
 quality:=i16(i32(i16(recovery_u16(out.row[8:])))*i32(i16(recovery_u16(out.row[10:])))/10000)
 if state==1&&quality>=9000{quality=9000}else{quality=max(100,quality)}
 if percent{
  scale,valid:=n.sb_f32(0x3C23D70A);if !valid{return out,0,false}
  quality=i16(n.sb_ftol(n.sb_add(n.sb_mul(n.sb_int(i32(quality)),scale,input.precision),n.sb_f64(0x3FE0000000000000),input.precision)))
  quality=min(100,quality)
 }
 return out,quality,true
}
