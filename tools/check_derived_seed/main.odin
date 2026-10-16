package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 index:=0
 if len(data)!=768 {os.exit(2)}
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for raw in 0..<256 {
  value,ok:=p.derived_goalkeeper_seed(transmute(i8)u8(raw),precision)
  if !ok || transmute(u8)value!=data[index] {fmt.eprintf("Seed mismatch p=%d raw=%d\n",precision,raw);os.exit(3)};index+=1
 }}
 fmt.println(index/1)
}
