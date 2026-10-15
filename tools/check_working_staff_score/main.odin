package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*7*65536 {os.exit(2)}
 index:=0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for b in ([7]i8{-128,-1,0,1,10,20,127}) {for w in -32768..<32768 {
  actual,ok:=p.working_staff_score(i16(w),b,precision)
  expected:=transmute(i8)data[index];index+=1
  if !ok||actual!=expected {fmt.eprintf("Mismatch p=%d word=%d byte=%d actual=%d expected=%d\n",precision,w,b,actual,expected);os.exit(3)}
 }}}
 fmt.println(index)
}
