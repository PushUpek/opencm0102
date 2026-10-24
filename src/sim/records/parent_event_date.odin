package records

Parent_Date :: struct {day:i16,year:u16,leap:u32}
parent_date_leap :: proc(year:u16)->bool {return year%4==0 && (year%100!=0 || year%400==0)}
// 54C5B0 positive low-word delta path. Deliberately preserves signed16
// addition/compare and year wrap, rather than normalizing with host dates.
parent_date_add :: proc(source:Parent_Date,delta:u32)->(out:Parent_Date,ok:bool){
 if i16(delta)<0 {return out,false}
 day:=i16(u16(source.day)+u16(delta));year:=source.year
 for _ in 0..<100 {
  limit:=i16(364);if parent_date_leap(year) {limit=365}
  if day<=limit {return {day,year,u32(parent_date_leap(year))},true}
  day-=limit+1;year+=1
 }
 return out,false
}
Parent_Date_Helper_Input :: struct {source,scratch:Parent_Date,delta:u32,flag:u8,alias:u32}
Parent_Date_Helper_Result :: struct {output,source,scratch:Parent_Date,flag:u8,registrations:u32}
// Alias0 separate,1 output==source,2 source==scratch,3 output==scratch,
// 4 all equal. Static initialization runs before reading aliased source.
parent_date_helper :: proc(input:Parent_Date_Helper_Input)->(out:Parent_Date_Helper_Result,ok:bool){
 if input.alias>4 || i16(input.delta)<0 {return out,false}
 source:=input.source;scratch:=input.scratch
 if input.alias==2 || input.alias==4 {scratch=source}
 out.flag=input.flag|1
 if input.flag&1==0 {scratch={40,1972,1};out.registrations=1}
 if input.alias==2 || input.alias==4 {source=scratch}
 out.output,ok=parent_date_add(source,input.delta);if !ok {return out,false}
 out.scratch=out.output;out.source=source
 if input.alias==1 || input.alias==2 || input.alias==4 {out.source=out.output}
 return out,true
}
