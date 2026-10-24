package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=73740||u32le(b)!=0x31574441||u32le(b[4:])!=3072||u32le(b[8:])!=24{os.exit(2)};defer delete(b)
 errors:=0
 for k in 0..<3072{row:=b[12+k*24:];v,ok:=n.action_direction_power(i8(u32le(row)),u32le(row[4:])!=0,u32le(row[8:])!=0,n.Precision(u32le(row[12:])));if !ok||v!=i32(u32le(row[20:])){if errors<20{fmt.eprintln(k,v,i32(u32le(row[20:])),row[:20])};errors+=1}}
 if errors!=0{fmt.eprintln("differences",errors);os.exit(3)}
 fmt.println("cases=3072 precisions=3 flags=2 mismatches=0")
}
