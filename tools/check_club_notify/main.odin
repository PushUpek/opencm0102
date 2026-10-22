package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*40||u32le(raw)!=0x314e4243||u32le(raw[4:])!=4096||u32le(raw[8:])!=40 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*40:];input:r.Club_Notify_Input
  input.club_id=i32(u32le(b[4:]));input.manager_present=u32le(b[8:])!=0;input.manager_id=i32(u32le(b[12:]));input.manager_9ace=u32le(b[16:]);input.manager_9a01=u32le(b[20:]);input.global_count=u32le(b[24:]);input.global_2350=u32le(b[28:]);input.global_235c=u32le(b[32:]);input.allocated_manager_rows=1
  notify,ok:=r.club_notify_immediate(input)
  if !ok||u32le(b)!=u32(k)||u32(notify)!=u32le(b[36:]) {fmt.eprintf("club notify mismatch %d\n",k);os.exit(3)}
 }
 input:r.Club_Notify_Input;input.club_id=24;input.global_count=32;input.global_2350=8;input.global_235c=32
 _,ok:=r.club_notify_immediate(input);if ok {os.exit(3)}
 input.manager_present=true;input.manager_id=16
 _,ok=r.club_notify_immediate(input);if ok {os.exit(3)}
 fmt.println("cases=4096 immediate club policy mismatches=0")
}
