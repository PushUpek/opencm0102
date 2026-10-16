package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=8+3146112*4 || u32le(raw)!=0x314e5250 || u32le(raw[4:])!=3146112 {os.exit(2)};defer delete(raw)
 index:=0
 for precision in ([3]n.Precision{.Bits_24,.Bits_53,.Bits_64}) {
  for value in -4096..=4096 {for divisor in 1..=128 {
   result,ok:=n.truncated_pressure_ratio(i32(value),u32(divisor),precision)
   expected:=i32(u32le(raw[8+index*4:]))
   if !ok || result!=expected {fmt.eprintf("numeric mismatch case=%d PC=%d value=%d divisor=%d got=%d expected=%d\n",index,precision,value,divisor,result,expected);os.exit(3)}
   index+=1
  }}
 }
 for pair in ([4][2]i32{{4097,1},{-4097,1},{0,0},{1,129}}) {_,ok:=n.truncated_pressure_ratio(pair[0],u32(pair[1]),.Bits_53);if ok {os.exit(4)}}
 _,ok:=n.truncated_pressure_ratio(10,1,n.Precision(25));if ok {os.exit(4)}
 fmt.printf("numeric_cases=%d mismatches=0 rejected=5\n",index)
}
