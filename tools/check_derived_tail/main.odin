package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 index:=0
 if len(data)!=3*16*8*256*156 {os.exit(2)}
 bits:=[16]u32{0,0x80000000,0x2f800000,0xaf800000,0x3d4ccccd,0xbd4ccccd,0x3f7fffff,0xbf7fffff,0x45800001,0xc5800001,0x477fffff,0xc77fffff,0x47800000,0xc7800000,0x4b7fffff,0xcb7fffff}
 for phase in 0..<3 {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for pattern in 0..<8 {for raw in 0..<256 {
  values:[34]f32;for &v,j in values {v=transmute(f32)bits[(raw+profile*j+pattern)%16]}
  result,ok:=p.derived_tail(values,transmute(i8)u8(raw),precision);if !ok {os.exit(3)}
  count:=8;if phase==1 {count=25};if phase==2 {count=45}
  for value,j in result[:count] {expected:=u16(data[index])|u16(data[index+1])<<8;index+=2;if transmute(u16)value!=expected {fmt.eprintf("Head mismatch p=%d profile=%d pattern=%d raw=%d field=%d actual=%d expected=%d\n",precision,profile,pattern,raw,j,value,transmute(i16)expected);os.exit(4)}}
 }}}}}
 fmt.println(3*3*16*8*256,index/2)
}
