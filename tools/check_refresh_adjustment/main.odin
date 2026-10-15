package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=2*16*4*65536 {os.exit(2)}
 masks:=[4]u16{0,0,1,0x101};index:=0
 for axis in 0..<2 {for profile in 0..<16 {for mode in 0..<4 {for v in -32768..<32768 {
  other:=transmute(i16)u16((profile*4703-32768)&65535)
  f33,f31:=i16(v),other
  if axis==1 {f33=other;f31=i16(v)}
  actual:=p.refresh_adjustment(f33,f31,transmute(i8)u8(profile*17),transmute(i8)u8(255-profile*13),transmute(i8)u8((profile*29)&255),mode!=0,masks[mode])
  if transmute(u8)actual!=data[index] {fmt.eprintf("Mismatch axis=%d profile=%d mode=%d v=%d actual=%d expected=%d\n",axis,profile,mode,v,actual,transmute(i8)data[index]);os.exit(3)}
  index+=1
 }}}}
 fmt.println(index)
}
