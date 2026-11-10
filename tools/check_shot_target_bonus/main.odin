package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)!=12+196608*24||u32le(b)!=0x31425453||u32le(b[4:])!=196608||u32le(b[8:])!=24{os.exit(2)}
 for k in 0..<196608{
  row:=b[12+k*24:];v:[6]u32;for &x,j in v{x=u32le(row[j*4:])}
  rating:=u16(v[1])+n.shot_target_bonus(u8(v[2]),u8(v[3]))
  counter:=u8(v[1]>>8)+1
  if u32(rating)!=v[4]||u32(counter)!=v[5]{fmt.eprintln("shot target bonus mismatch",k,v,rating,counter);os.exit(3)}
 }
 fmt.println("cases=196608 target_bonus=true mismatches=0")
}
