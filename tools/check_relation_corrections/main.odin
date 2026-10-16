package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=4*3*2*16*256*136 {os.exit(2)}
 attributes:=[12]i8{-128,0,1,5,20,24,25,26,49,50,51,127}
 bits:=[12]u32{0,0x80000000,0x2f800000,0xaf800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001}
 index:=0
 for phase in 1..=4 {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for side in 0..<2 {for pattern in 0..<16 {for raw in 0..<256 {
  values:[34]f32;for &v,j in values {v=transmute(f32)bits[(raw+j+pattern)%12]}
  slots:[12]u32
  for g in 0..<4 {for j in 0..<3 {token:=(raw+j)%4;if pattern&(1<<uint(g))!=0 {token=(raw/4)%4};if (raw/32)%4!=2 {slots[g*3+j]=u32(token+1)}}}
  relations:=p.Working_Relations{[3]u32{slots[0],slots[1],slots[2]},[3]u32{slots[3],slots[4],slots[5]},[3]u32{slots[6],slots[7],slots[8]},[3]u32{slots[9],slots[10],slots[11]}}
  rp:=&relations;if (raw/32)%4==1 {rp=nil}
  input:=p.Working_Relation_Context{active=true,relations=rp,clubs={1,2},managers={3,4},side=u8(side),staff59=attributes[(raw/12)%12],staff5b=attributes[raw%12]}
  if (raw/32)%4==3 {input.clubs={};input.managers={}}
  result,ok:=p.working_relation_corrections(values,input,precision,phase);if !ok {os.exit(3)}
  for value,j in result {expected:=u32le(data[index:]);index+=4;if transmute(u32)value!=expected {fmt.eprintf("Mismatch phase=%d p=%d side=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",phase,precision,side,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(4)}}
 }}}}}
 fmt.println(index/136)
}
