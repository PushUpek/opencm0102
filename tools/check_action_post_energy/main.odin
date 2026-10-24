package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(raw)
 if len(raw)!=12+12288*20||u32le(raw)!=0x31454f50||u32le(raw[4:])!=12288||u32le(raw[8:])!=20{os.exit(2)}
 for k in 0..<12288 {
  b:=raw[12+k*20:];out,ok:=n.action_post_energy(u32le(b[8:]),i8(u8(u32le(b[12:]))),n.Precision(u32le(b[4:])))
  if u32le(b)!=u32(k)||!ok||out!=u32le(b[16:]){fmt.eprintf("post-energy mismatch case=%d\n",k);os.exit(3)}
 }
 fmt.println("cases=12288 staff_bytes=256 field_patterns=16 precisions=3 mismatches=0")
}
