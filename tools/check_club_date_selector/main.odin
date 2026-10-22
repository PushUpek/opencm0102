package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+65536*36||u32le(raw)!=0x31534443||u32le(raw[4:])!=65536||u32le(raw[8:])!=36 {os.exit(2)}
 for k in 0..<65536 {
  b:=raw[12+k*36:];lo,hi,id,flag,base:=u32le(b[4:]),u32le(b[8:]),u32le(b[12:]),u32le(b[16:]),u32le(b[20:])
  selector:=r.club_date_selector(id,lo,hi,flag)
  if u32le(b)!=u32(k)||u32(r.club_record_upper_partition(id,lo,hi))!=u32le(b[24:])||u32(selector)!=u32le(b[28:])||r.club_date_address(base,id,u32(selector))!=u32le(b[32:]) {fmt.eprintf("club-date-selector mismatch %d\n",k);os.exit(3)}
 }
 fmt.println("cases=65536 predicate/selector/address mismatches=0")
}
