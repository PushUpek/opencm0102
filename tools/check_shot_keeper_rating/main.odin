package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)!=12+196608*28||u32le(b)!=0x31524B42||u32le(b[4:])!=196608||u32le(b[8:])!=28{os.exit(2)}
 for k in 0..<196608{
  row:=b[12+k*28:];v:[7]u32;for &x,j in v{x=u32le(row[j*4:])}
  first,bound:=n.shot_keeper_rating_boost(i16(v[1]),i32(v[3]),n.Precision(v[0]))
  last:=n.shot_keeper_rating_finish(i16(first),i16(v[2]),n.Precision(v[0]))
  if u32(first)!=v[5]||u32(bound)!=v[4]||u32(i32(last))!=v[6]{fmt.eprintln("shot keeper rating mismatch",k,v,first,bound,last);os.exit(3)}
 }
 fmt.println("cases=196608 keeper_rating=true mismatches=0")
}
