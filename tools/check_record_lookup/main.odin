package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+20480*22 || u32le(raw)!=0x31504b4c || u32le(raw[4:])!=20480 || u32le(raw[8:])!=22 {os.exit(2)};defer delete(raw)
 for k in 0..<20480 {b:=raw[12+k*22:];tokens:[20]u32;for &v,i in tokens {v=u32(b[i])};result:=g.record_lookup(tokens,u32(b[20]));if result!=i32(i8(b[21])) {fmt.eprintf("lookup mismatch case=%d got=%d expected=%d\n",k,result,i8(b[21]));os.exit(3)}}
 fmt.println("cases=20480 mismatches=0")
}
