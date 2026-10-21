package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=198*30 {os.exit(2)};defer delete(raw)
 for k in 0..<198 {
  row:=raw[k*30:];base:=u32le(row);p:=n.Precision(u32le(row[4:]));flag:=u32le(row[8:]);precisions:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64};expected_p:=precisions[(k/2)%3]
  bits,ok:=n.decision_distance_cube(transmute(u32)f32(base),p)
  expected:=u64(u32le(row[12:]))|u64(u32le(row[16:]))<<32
  if base!=u32(k/6) || p!=expected_p || flag!=u32(k%2) || !ok || bits!=expected {fmt.eprintf("distance power mismatch case=%d\n",k);os.exit(3)}
 }
 fmt.println("distance-power cases=198 stored-double mismatches=0")
}
