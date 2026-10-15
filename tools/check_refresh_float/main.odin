package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*16*6*3*256*4 {os.exit(2)}
 masks:=[3]u16{0,1,0x101};earlier:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536};index:=0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for path in 0..<6 {for mask in masks {for counter in -128..<128 {
  rt:u8=6;phase:u8=0;cv:i16=13
  if path==0 {rt=8};if path==1 {rt=10};if path==2 {phase=1};if path==3 {cv=12};if path==5 {cv=32767}
  actual,ok:=p.refresh_context_float(i8(counter),transmute(i8)u8(profile*17),transmute(i8)u8(255-profile*13),rt,phase,cv,earlier[profile%8],mask,precision)
  expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if !ok||transmute(u32)actual!=expected {fmt.eprintf("Mismatch p=%d profile=%d path=%d mask=%x counter=%d actual=%x expected=%x\n",precision,profile,path,mask,counter,transmute(u32)actual,expected);os.exit(3)}
 }}}}}
 fmt.println(index/4)
}
