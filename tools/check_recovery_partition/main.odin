package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+65536*40||u32le(raw)!=0x31505241||u32le(raw[4:])!=65536||u32le(raw[8:])!=40 {os.exit(2)}
 for k in 0..<65536 {
  b:=raw[12+k*40:];out,ok:=r.recovery_active_partition(i32(u32le(b[4:])),i32(u32le(b[8:])),i16(u32le(b[12:])),i16(u32le(b[16:])))
  if !ok||u32le(b)!=u32(k)||out.half_rate!=i32(u32le(b[20:]))||out.full_rate!=i32(u32le(b[24:]))||out.injured!=i32(u32le(b[28:]))||out.penalty!=i32(u32le(b[32:]))||u32(out.expire)!=u32le(b[36:]) {fmt.eprintf("recovery partition mismatch %d\n",k);os.exit(3)}
 }
 _,bad:=r.recovery_active_partition(-1,0,0,0);if bad {os.exit(3)}
 _,bad=r.recovery_active_partition(0,4097,0,0);if bad {os.exit(3)}
 fmt.println("cases=65536 partition/expiry-boundary mismatches=0")
}
