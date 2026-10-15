package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
State :: struct {data:[]u8,index:int}
one :: proc(s:^State,profile,path,raw:int,mask:u16,precision:p.Precision) {
 bases:=[16]f32{0,transmute(f32)u32(0x80000000),-0.225,-0.1,0.1,-1.3,20,65536,-65536,0.0000152587890625,-0.0000152587890625,5.5,0.125,-0.125,1,-1}
 words:=[16]i16{-32768,-256,-128,-1,0,1,10,20,40,100,127,128,255,256,32766,32767}
 slots:=[10]int{0,10,-1,11,127,-128,1,5,9,2}
 effective:=mask
 if path==0 || slots[path]<0 || slots[path]>10 {effective=0}
 actual,ok:=p.working_finish(bases[profile],path<3,path!=3 && path!=4,words[profile],transmute(i8)u8(raw),effective,precision)
 i:=s.index;expected:=u32(s.data[i])|u32(s.data[i+1])<<8|u32(s.data[i+2])<<16|u32(s.data[i+3])<<24;s.index+=4
 if !ok || transmute(u32)actual!=expected {fmt.eprintf("Mismatch p=%d profile=%d path=%d raw=%d mask=%x actual=%x expected=%x\n",precision,profile,path,raw,mask,transmute(u32)actual,expected);os.exit(3)}
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*(16*10*256+65536)*4 {os.exit(2)}
 s:=State{data=data}
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {
  for profile in 0..<16 {for path in 0..<10 {for raw in 0..<256 {one(&s,profile,path,raw,u16(raw+(profile<<8)),precision)}}}
  for mask in 0..<65536 {one(&s,mask%16,6+mask%4,(mask*29)&255,u16(mask),precision)}
 }
 fmt.println(s.index/4)
}
