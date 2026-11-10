package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)!=12+197088*32||u32le(b)!=0x31524B53||u32le(b[4:])!=197088||u32le(b[8:])!=32{os.exit(2)}
 for k in 0..<197088{
  row:=b[12+k*32:];v:[8]u32;for &x,j in v{x=u32le(row[j*4:])}
  raw,ok:=n.shot_keeper_ratio(i16(v[1]),i16(v[2]),v[3]!=0,u8(v[4]),n.Precision(v[0]))
  flags:=n.shot_keeper_flags(i16(v[2]),v[5]!=0)
  if !ok||raw!=v[6]||u32(flags[0])|u32(flags[1])<<8!=v[7]{fmt.eprintln("shot keeper mismatch",k,v,raw,flags);os.exit(3)}
 }
 fmt.println("cases=197088 ratio_and_flags=true mismatches=0")
}
