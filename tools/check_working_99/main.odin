package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
State :: struct {data:[]u8,index:int}
one :: proc(s:^State,ci,mod,raw:int,first,second:u16,gate:int,precision:p.Precision) {
 mods:=[16]u32{0,0x80000000,0x2f800000,0xaf800000,0x3dcccccd,0xbdcccccd,0x3eb33333,0xbeb33333,0x3f000001,0xbf000001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x37800001,0xb7800001}
 commons:=[8]i16{-32768,-1,0,1,150,151,32766,32767};related:=[4]i32{89,90,-1,99}
 f,t:=first,second;if mod<3 {f=0;t=0}
 actual,ok:=p.working_99_attribute(commons[ci],transmute(i8)u8(raw),transmute(f32)mods[mod],f,t,gate%2!=0,related[gate/2]>=90,precision)
 i:=s.index;expected:=u32(s.data[i])|u32(s.data[i+1])<<8|u32(s.data[i+2])<<16|u32(s.data[i+3])<<24;s.index+=4
 if !ok || transmute(u32)actual!=expected {fmt.eprintf("Working +99 mismatch p=%d ci=%d mod=%d raw=%d masks=%x/%x gate=%d actual=%x expected=%x\n",precision,ci,mod,raw,first,second,gate,transmute(u32)actual,expected);os.exit(3)}
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*(8*16*256+65536)*8*4 {os.exit(2)}
 seconds:=[8]u16{0,0x80,0x800,0x880,0x8a0,0x8ac,0x20,0xffff}
 s:=State{data=data}
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {
  for ci in 0..<8 {for mod in 0..<16 {for raw in 0..<256 {for gate in 0..<8 {one(&s,ci,mod,raw,u16(raw+(mod<<8)),seconds[mod%8],gate,precision)}}}}
  for mask in 0..<65536 {for gate in 0..<8 {one(&s,mask%8,3+mask%13,(mask*29)&255,u16(mask),u16(((mask<<5)|(mask>>11))~0x880),gate,precision)}}
 }
 fmt.println(s.index/4)
}
