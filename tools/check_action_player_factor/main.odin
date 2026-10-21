package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+73728*24 || u32le(raw)!=0x31465041||u32le(raw[4:])!=73728||u32le(raw[8:])!=24 {os.exit(2)}
 precisions:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<73728 {
  b:=raw[12+k*24:];pc:=u32le(b[4:]);alias:=u32le(b[16:])
  if u32le(b)!=u32(k)||pc!=u32(k/768%3)||alias!=u32(k/256%3)||u32le(b[12:])!=u32(k%256) {os.exit(3)}
  value,ok:=n.action_player_factor(u32le(b[8:]),i8(u8(u32le(b[12:]))),alias!=0,alias==1,precisions[pc])
  if !ok||value!=i32(u32le(b[20:])) {fmt.eprintf("action-player-factor mismatch case=%d\n",k);os.exit(3)}
 }
 invalids:=[3]u32{0x7fc00000,0x7f800000,0x00000001}
 for invalid in invalids {_,ok:=n.action_player_factor(invalid,0,false,false,.Bits_64);if ok {os.exit(3)}}
 fmt.println("cases=73728 mismatches=0")
}
