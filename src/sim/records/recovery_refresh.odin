package records
import n "../numeric"

Recovery_Refresh_Input :: struct {
 record_present,info_present:bool,
 id,record_count,index_limit:i32,
 club24,club39:bool,
 info34:i8,
 row:[31]u8,
 current,date_scratch:[8]u8,
 precision:n.Precision,
}
Recovery_Refresh_Result :: struct {
 row:[31]u8,
 date_scratch:[8]u8,
 elapsed:i32,
 updated:bool,
}
recovery_u16 :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
recovery_u32 :: proc(b:[]u8)->u32 {return u32(recovery_u16(b))|u32(recovery_u16(b[2:]))<<16}
recovery_put16 :: proc(b:[]u8,v:u16){b[0]=u8(v);b[1]=u8(v>>8)}
recovery_put32 :: proc(b:[]u8,v:u32){recovery_put16(b,u16(v));recovery_put16(b[2:],u16(v>>16))}

// 0054CC30's absolute difference, not a replacement Gregorian day count:
// borrow uses the later date's year; the caller multiplies year delta by 365.
recovery_date_gap :: proc(a_input,b_input:[8]u8)->(day:i16,year:u16,ok:bool){
 a,b:=a_input,b_input
 da,db:=i32(i16(recovery_u16(a[:]))),i32(i16(recovery_u16(b[:])))
 ya,yb:=i32(recovery_u16(a[2:])),i32(recovery_u16(b[2:]))
 if da<0||da>365||db<0||db>365||ya<1800||ya>2200||yb<1800||yb>2200 {return 0,0,false}
 if ya<yb || (ya==yb&&da<db) {da,db=db,da;ya,yb=yb,ya}
 days,years:=da-db,ya-yb
 if days<0 {
  leap:=ya%4==0 && (ya%100!=0 || ya%400==0)
  days+=365+i32(leap);years-=1
 }
 return i16(days),u16(years),true
}

// Complete 0062C680 after its one-time date/atexit initialization. Cold refresh
// supports no club pointers and no active injury row. Other cold paths reject.
// Early exits retain their original order and do not inspect ignored fields.
recovery_refresh_clubless :: proc(input_value:Recovery_Refresh_Input)->(out:Recovery_Refresh_Result,ok:bool){
 input:=input_value
 out.row=input.row;out.date_scratch=input.date_scratch
 if !input.record_present {return out,true}
 if input.id>=input.record_count {return out,true}
 if input.id<0 {return out,false}
 if !input.info_present {return out,true}
 if recovery_u32(input.row[:])==recovery_u32(input.current[:]) {return out,true}
 last:[8]u8;copy(last[:],input.row[:8])
 day,year,date_ok:=recovery_date_gap(input.current,last)
 if !date_ok {return out,false}
 elapsed:=i32(year)*365+i32(day)
 if elapsed<0||elapsed>4096 {return out,false}
 index:=i32(recovery_u32(input.row[14:]))
 if index>input.index_limit || index< -1 {index= -1;recovery_put32(out.row[14:],0xffffffff)}
 if index!= -1 || input.club24 || input.club39 {return out,false}
 v8,va,values_ok:=n.recovery_clubless_values(i16(recovery_u16(input.row[8:])),i16(recovery_u16(input.row[10:])),i16(recovery_u16(input.row[12:])),i8(input.row[30]),input.info34,elapsed,input.precision)
 if !values_ok {return out,false}
 recovery_put16(out.date_scratch[:],u16(day));recovery_put16(out.date_scratch[2:],year)
 recovery_put16(out.row[8:],u16(v8));recovery_put16(out.row[10:],u16(va))
 copy(out.row[:8],input.current[:]);out.elapsed=elapsed;out.updated=true
 return out,true
}

// 0062ED70's returned pointer is normalized to a one-based 48-byte row token.
// Null input invokes diagnostics in the original and is outside this wrapper.
recovery_lookup_clubless :: proc(input:Recovery_Refresh_Input,injury_row_count:int)->(out:Recovery_Refresh_Result,token:u32,ok:bool){
 out.row=input.row;out.date_scratch=input.date_scratch
 if !input.record_present {return out,0,false}
 if input.id>=input.record_count {return out,0,true}
 out,ok=recovery_refresh_clubless(input);if !ok {return out,0,false}
 index:=i32(recovery_u32(out.row[14:]))
 if index== -1 {return out,0,true}
 if index<0||int(index)>=injury_row_count {return out,0,false}
 return out,u32(index)+1,true
}

// 0062ECE0: independent read, no refresh. Uses signed bytes at row+12/+13.
recovery_hint :: proc(input_value:Recovery_Refresh_Input)->(u8,bool){
 input:=input_value
 if !input.record_present || input.id>=input.record_count {return 0,true}
 if input.id<0 {return 0,false}
 if !input.info_present {return 0,true}
 if i8(input.row[18])<0 {return 0,true}
 return u8(max(1,i32(i8(input.row[19])))),true
}
