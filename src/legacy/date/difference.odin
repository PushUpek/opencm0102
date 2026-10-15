package legacy_date
// 0x0054CDB0. These are raw day/year fields, not a civil-date interpretation.
Raw_Date :: struct {day:i16,year:u16}
year_days :: proc(year:int)->int {
 if year%4==0 && (year%100!=0 || year%400==0) {return 366}
 return 365
}
difference :: proc(first,second:Raw_Date)->i32 {
 result:=int(first.day)-int(second.day)
 // Original forward and backward loops inspect different year offsets.
 if first.year<second.year {
  for y in int(first.year)..<int(second.year) {result-=year_days((y-1)&65535)}
 } else if first.year>second.year {
  y:=int(first.year)
  for y>int(second.year) {y-=1;result+=year_days(y)}
 }
 return i32(result)
}
