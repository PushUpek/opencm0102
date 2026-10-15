package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
check :: proc(data:[]u8,index:^int,actual:i16,ok:bool) {
 if index^+2>len(data) {os.exit(2)}
 expected:=transmute(i16)(u16(data[index^])|u16(data[index^+1])<<8)
 if !ok||actual!=expected {fmt.eprintf("Mismatch index=%d actual=%d expected=%d\n",index^/2,actual,expected);os.exit(3)}
 index^+=2
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*16*7*65536*2 {os.exit(2)}
 precisions:=[3]p.Precision{.Bits_24,.Bits_53,.Bits_64}
 floats:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536};index:=0
 for precision in precisions {for profile in 0..<16 {for modern in 0..<2 {for v in -32768..<32768 {
  actual,ok:=p.refresh_common_initial(i16(v),floats[profile%8],floats[(profile+3)%8],modern!=0,u8(profile*17),transmute(i8)u8((profile*29)&255),precision)
  check(data,&index,actual,ok)
 }}}}
 for precision in precisions {for profile in 0..<16 {for v in -32768..<32768 {
  actual,ok:=p.refresh_common_adjust(i16(v),transmute(i8)u8(profile*17),transmute(i8)u8(255-profile*13),precision)
  check(data,&index,actual,ok)
 }}}
 masks:=[4]u16{0,0,1,0x101}
 for precision in precisions {for profile in 0..<16 {for state in 0..<4 {for v in -32768..<32768 {
  base:=transmute(i16)u16((profile*4703-32768)&65535);cap:=transmute(i16)u16((profile*5309-32768)&65535)
  if profile==15 {cap=32767}
  actual,ok:=p.refresh_common_finish(i16(v),base,cap,state!=0,masks[state],profile%2!=0,precision)
  check(data,&index,actual,ok)
 }}}}
 if index!=len(data) {os.exit(2)}
 fmt.println(3*16*2*65536,3*16*65536,3*16*4*65536)
}
