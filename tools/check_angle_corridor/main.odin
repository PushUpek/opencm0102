package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<12 || u32le(raw)!=0x31434e41 {os.exit(2)};defer delete(raw)
 scenarios,queries:=int(u32le(raw[4:])),int(u32le(raw[8:]));if scenarios!=36 || queries!=23328 {os.exit(2)}
 offset,cases:=12,0
 for scenario in 0..<scenarios {
  if offset+4+216*23+queries*6>len(raw) {os.exit(2)}
  precision:=u32le(raw[offset:]);if precision!=24 && precision!=53 && precision!=64 {os.exit(2)};offset+=4
  input:g.Corridor_Input
  for side in 0..<2 {for cell in 0..<108 {c:=&input.cells[side][cell];c.count=i8(raw[offset]);offset+=1;for &p in c.players {p.slot=i8(raw[offset]);p.busy=i8(raw[offset+1]);offset+=2}}}
  for k in 0..<queries {
   b:=raw[offset:];offset+=6;input.match_side=b[0];input.x=i8(b[1]);input.y=i8(b[2]);input.target_x=i8(b[3]);input.target_y=i8(b[4]);value,ok:=g.angle_corridor_count(input)
   if !ok || value!=b[5] {fmt.eprintf("mismatch scenario=%d query=%d coords=%v/%v %v/%v got=%d expected=%d\n",scenario,k,input.x,input.y,input.target_x,input.target_y,value,b[5]);os.exit(3)};cases+=1
  }
 }
 if offset!=len(raw) {os.exit(2)}
 fmt.printf("cases=%d mismatches=0\n",cases)
}
