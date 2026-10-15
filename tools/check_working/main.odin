package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*6*8*65536*2*4 {os.exit(2)}
 skills:=[6]i8{0,1,10,20,-128,127}
 modifiers:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536}
 index,count:=0,0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for skill in skills {for modifier in modifiers {for common in -32768..<32768 {
  actual,ok:=p.working_attribute(i16(common),skill,modifier,precision)
  for field in 0..<2 {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if !ok||transmute(u32)actual!=expected {fmt.eprintf("Mismatch precision=%d common=%d skill=%d modifier=%g field=%d actual=%x expected=%x\n",precision,common,skill,modifier,field,transmute(u32)actual,expected);os.exit(3)}
   count+=1
  }
 }}}}
 fmt.println(count)
}
