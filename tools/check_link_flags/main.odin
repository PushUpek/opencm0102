package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*3*40*256*48*4 {os.exit(2)}
 extras:=[8]u32{0,0x17,0x2088,0x38da00,0x38fa9f,0xffffffff,0x40000,0x40}
 strengths:=[6]i16{-32768,4249,4250,4251,32767,0}
 values:=[12]u32{0,0x80000000,0x37800000,0xb7800000,0x3f800001,0xbf800001,0x4b000001,0xcb000001,0x03800000,0x83800000,0x7b800000,0xfb800000}
 index:=0
 for phase in 1..=3 {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for pattern in 0..<40 {for quality in 0..<256 {for raw in 0..<48 {
  flags:u32=0;if pattern<32 {flags=u32(1)<<u32(pattern)} else {flags=extras[pattern-32]}
  has_other:=flags&0x2088!=0 || raw%2!=0
  value,ok:=p.working_link_flags(transmute(f32)values[raw%12],flags,transmute(i8)u8(quality),transmute(i8)u8((raw*7-128)&255),has_other,strengths[raw%6],precision,phase)
  expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if !ok || transmute(u32)value!=expected {fmt.eprintf("Flags mismatch phase=%d p=%d flags=%x quality=%d raw=%d actual=%x expected=%x\n",phase,precision,flags,quality,raw,transmute(u32)value,expected);os.exit(3)}
 }}}}}
 fmt.println(index/4)
}
