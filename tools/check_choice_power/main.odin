package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+180*29 || u32le(raw)!=0x31575043 || u32le(raw[4:])!=180 || u32le(raw[8:])!=29 {os.exit(2)};defer delete(raw)
 for k in 0..<180 {
  b:=raw[12+k*29:];value,ok:=n.choice_power_bonus(b[0],n.Precision(b[1]))
  if !ok || b[2]>1 || b[3]>4 || b[4]>1 || value!=i32(u32le(b[5:])) {fmt.eprintf("choice power mismatch case=%d got=%d expected=%d\n",k,value,i32(u32le(b[5:])));os.exit(3)}
 }
 for count in 3..<256 {_,ok:=n.choice_power_bonus(u8(count),.Bits_64);if ok {os.exit(3)}}
 _,ok:=n.choice_power_bonus(0,n.Precision(0));if ok {os.exit(3)}
 fmt.println("cases=180 mismatches=0 invalid_inputs_rejected=254")
}
