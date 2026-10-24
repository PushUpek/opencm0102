package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)};b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+3072*131088||u32le(b)!=0x31435241||u32le(b[4:])!=3072||u32le(b[8:])!=131088{os.exit(2)};defer delete(b)
 for k in 0..<3072{row:=b[12+k*131088:];if u32le(row)!=u32(k){os.exit(3)};i:=g.Action_Assign_Carrier_Input{base=u32le(row[8:]),subject=u8(u32le(row[12:]))};copy(i.match[:],row[16:65552]);o,ok:=g.action_assign_carrier(i);if !ok{fmt.eprintln("carrier domain",k);os.exit(3)};for x,j in o.match{if x!=row[65552+j]{fmt.eprintln("carrier mismatch",k,j,x,row[65552+j]);os.exit(3)}}}
 fmt.println("cases=3072 whole_match_bytes=65536 mismatches=0")
}
