package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
State :: struct {data:[]u8,index:int}
one :: proc(s:^State,common:i16,skill:i8,bits:u32,precision:p.Precision) {
 actual,ok:=p.working_attribute_float(common,skill,transmute(f32)bits,precision)
 for field in 0..<2 {
  i:=s.index;expected:=u32(s.data[i])|u32(s.data[i+1])<<8|u32(s.data[i+2])<<16|u32(s.data[i+3])<<24;s.index+=4
  if !ok || transmute(u32)actual!=expected {fmt.eprintf("Working float mismatch p=%d common=%d skill=%d modifier=%x field=%d actual=%x expected=%x\n",precision,common,skill,bits,field,transmute(u32)actual,expected);os.exit(3)}
 }
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*(8*16*256+4*65536)*2*4 {os.exit(2)}
 mods:=[16]u32{0,0x80000000,0x2f800000,0xaf800000,0x3dcccccd,0xbdcccccd,0x3eb33333,0xbeb33333,0x3f000001,0xbf000001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x37800001,0xb7800001}
 s:=State{data=data}
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {
  for common in ([8]i16{-32768,-1,0,1,150,151,32766,32767}) {for modifier in mods {for skill in -128..<128 {one(&s,common,i8(skill),modifier,precision)}}}
  for j in 2..<6 {for common in -32768..<32768 {one(&s,i16(common),0,mods[j],precision)}}
 }
 fmt.println(s.index/4)
}
