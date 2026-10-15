package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
input_bits :: proc(i:int)->u32 {
 j:=u32(i&16383)
 switch i>>14 {case 0:return j;case 1:return 0x3f800000+j-8192;case 2:return 0x41800000+j-8192;case 3:return 0x2f800000+u32((u64(j)*1664525+1013904223)%0x18000001);case:return 0x47800000-16383+j}
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*81920*2*4 {os.exit(2)}
 index:=0
 for prec in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for i in 0..<81920 {for high in 0..<2 {
  actual,ok:=p.working_b5_curve(transmute(f32)input_bits(i),high!=0,prec)
  expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if !ok || transmute(u32)actual!=expected {fmt.eprintf("B5 curve mismatch p=%d i=%d input=%x high=%d actual=%x expected=%x\n",prec,i,input_bits(i),high,transmute(u32)actual,expected);os.exit(3)}
 }}}
 fmt.println(index/4)
}
