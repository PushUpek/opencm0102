package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)!=12+196608*16||u32le(b)!=0x314D4953||u32le(b[4:])!=196608||u32le(b[8:])!=16{os.exit(2)}
 for k in 0..<196608{
  row:=b[12+k*16:];value:=n.shot_intercept_margin(i16(u32le(row)),i32(u32le(row[4:])),i32(u32le(row[8:])))
  if i32(value)!=i32(u32le(row[12:])){fmt.eprintln("shot intercept margin mismatch",k,value,i32(u32le(row[12:])));os.exit(3)}
 }
 fmt.println("cases=196608 shot_intercept_margin=true mismatches=0")
}
