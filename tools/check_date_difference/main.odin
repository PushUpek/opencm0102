package main
import "core:os"
import "core:fmt"
import d "../../src/legacy/date"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 years:=[16]int{0,1,4,99,100,399,400,1899,1900,1999,2000,2001,2099,2100,65534,65535};index:=0
 for y,p in years {for delta in -1..<2 {
  second:=y+delta;if second<0||second>65535 {continue}
  for day in -32768..<32768 {
   actual:=d.difference({i16(day),u16(y)},{transmute(i16)u16((p*4703-32768)&65535),u16(second)})
   if index+4>len(data) {os.exit(2)}
   expected:=transmute(i32)(u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24)
   if actual!=expected {fmt.eprintf("Date mismatch year=%d delta=%d day=%d actual=%d expected=%d\n",y,delta,day,actual,expected);os.exit(3)}
   index+=4
  }
 }}
 if index!=len(data) {os.exit(2)}
 fmt.println(index/4)
}
