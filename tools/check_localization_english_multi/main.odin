package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return r.ldb_word(b)}
main :: proc(){if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+272*1236||u32le(raw)!=0x314d4c43||u32le(raw[4:])!=272||u32le(raw[8:])!=1236 {os.exit(2)};defer delete(raw)
 for k in 0..<272 {b:=raw[12+k*1236:];if u32le(b)!=u32(k) {os.exit(3)};args:[3][]u8;for &a,j in args {v,ok:=r.ldb_z(b[20+j*64:20+(j+1)*64]);if !ok {os.exit(2)};a=v};out,length,offset,ok:=r.localization_english_multi(u32le(b[4:]),args,i32(u32le(b[8:])));if !ok||length!=u32le(b[12:])||offset!=u32le(b[16:]) {fmt.eprintf("multi case=%d length/domain model=%d native=%d\n",k,length,u32le(b[12:]));os.exit(3)};for byte,j in out {if byte!=b[212+j] {fmt.eprintf("multi case=%d byte=%d model=%x native=%x\n",k,j,byte,b[212+j]);os.exit(3)}}};fmt.println("cases=272 templates=17 languages=English/default mismatches=0")}
