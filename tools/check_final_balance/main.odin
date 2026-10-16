package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=2*3*16*16*144*136 {os.exit(2)}
 denominators:=[16]i32{-2147483648,-1,0,1,39,40,41,100,3999,4000,4001,100000,2147483647,16777215,16777216,16777217}
 numerators:=[12]i32{-2147483648,-1,0,1,2,100,101,102,2147483647,16777215,16777216,16777217}
 attributes:=[12]i8{-128,0,1,5,20,24,25,26,49,50,51,127}
 bits:=[12]u32{0,0x80000000,0x2f800000,0xaf800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001}
 index:=0
 for phase in 1..=2 {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for pattern in 0..<16 {for raw in 0..<144 {
  values:[34]f32;for &v,j in values {v=transmute(f32)bits[(raw+j+pattern)%12]}
  input:=p.Working_Final_Balance_Input{active=true,present=pattern%4!=0,denominator=denominators[profile],negative=numerators[raw%12],positive=numerators[(raw/12+pattern)%12],staff5b=attributes[(raw/12)%12]}
  result,ok:=p.working_final_balance(values,input,precision,phase);if !ok {os.exit(3)}
  for value,j in result {expected:=u32le(data[index:]);index+=4;if transmute(u32)value!=expected {fmt.eprintf("Mismatch phase=%d p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",phase,precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(4)}}
 }}}}}
 fmt.println(index/136)
}
