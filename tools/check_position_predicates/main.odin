package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=16+65536*5+256*2+262144*4 || u32le(raw)!=0x31535050 || u32le(raw[4:])!=65536 || u32le(raw[8:])!=256 || u32le(raw[12:])!=262144 {os.exit(2)};defer delete(raw)
 offset:=16
 for k in 0..<65536 {
  b:=raw[offset:];offset+=5;actual:=[3]bool{g.position_half(b[0],i8(b[1])),g.position_end(b[0],i8(b[1])),g.position_own_end(b[0],i8(b[1]))}
  for v,i in actual {if u8(v)!=b[2+i] {fmt.eprintf("position mismatch row=%d function=%d\n",k,i);os.exit(3)}}
 }
 for k in 0..<256 {b:=raw[offset:];offset+=2;if u8(g.position_wide(i8(b[0])))!=b[1] {fmt.eprintf("wide mismatch row=%d\n",k);os.exit(3)}}
 for k in 0..<262144 {b:=raw[offset:];offset+=4;if u8(g.position_box_target(b[0],i8(b[1]),i8(b[2])))!=b[3] {fmt.eprintf("box mismatch row=%d\n",k);os.exit(3)}}
 fmt.println("rows=327936 comparisons=459008 mismatches=0")
}
