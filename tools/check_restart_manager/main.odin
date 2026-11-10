package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)!=12+81920*20||u32le(b)!=0x31474D52||u32le(b[4:])!=81920||u32le(b[8:])!=20{os.exit(2)}
 for k in 0..<81920{
  row:=b[12+k*20:];value,ok:=n.restart_manager(u64le(row[4:]),i32(u32le(row)))
  if !ok||value!=u64le(row[12:]){fmt.eprintln("restart manager mismatch",k,u32le(row),u64le(row[4:]),value,u64le(row[12:]));os.exit(3)}
 }
 fmt.println("cases=81920 restart_manager=true mismatches=0")
}
