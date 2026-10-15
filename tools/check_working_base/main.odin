package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*5*8*256*7*4 {os.exit(2)}
 index,count:=0,0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for age in ([5]i8{-128,0,36,37,127}) {for modifier in ([8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536}) {for skill in -128..<128 {for common in ([7]i16{-32768,-1,0,150,151,32766,32767}) {
  actual,high,ok:=p.working_base(common,i8(skill),age,modifier,precision)
  expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if !ok||high!=(common>150)||transmute(u32)actual!=expected {fmt.eprintf("Mismatch p=%d age=%d common=%d skill=%d modifier=%g actual=%x expected=%x\n",precision,age,common,skill,modifier,transmute(u32)actual,expected);os.exit(3)}
  count+=1
 }}}}}
 fmt.println(count)
}
