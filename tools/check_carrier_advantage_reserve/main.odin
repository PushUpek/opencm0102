package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil||len(raw)!=12+20736*20||u32le(raw)!=0x31565243||u32le(raw[4:])!=20736||u32le(raw[8:])!=20{os.exit(2)}
 defer delete(raw)
 for k in 0..<20736{
  row:=raw[12+k*20:]
  actual,ok:=n.carrier_advantage_reserve(u32le(row[12:]),i8(i32(u32le(row[8:]))),n.Precision(u32le(row[4:])))
  if !ok||u32le(row)!=u32(k)||actual!=u32le(row[16:]){fmt.eprintln("reserve mismatch",k,ok,actual,u32le(row[16:]));os.exit(3)}
 }
 fmt.println("cases=20736 mismatches=0")
}
