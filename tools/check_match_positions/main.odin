package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
import m "../../src/legacy/match"
import p "../../src/sim/penalty"
le :: proc(b:[]u8)->int {return int(u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24)}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 bundle,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(bundle)
 output,err:=os.read_entire_file(os.args[2],context.allocator);if err!=nil {os.exit(1)};defer delete(output)
 offset,index,readers,penalties:=4,0,0,0
 count:=le(bundle)
 for pair in 0..<count {
  ctx:m.Position_Context
  for side in 0..<2 {
   n:=le(bundle[offset:]);offset+=4
   decoded,ok:=t.decode_pct(bundle[offset:offset+n]);if !ok {os.exit(2)};offset+=n
   ctx.tactics[side]=decoded
  }
  for side in 0..<2 {for slot in 0..<256 {for alt in 0..<256 {
   first,second,alternate,ok:=m.position_masks(&ctx,{transmute(i8)u8(slot),transmute(i8)u8(alt),i8(side)})
   if !ok {os.exit(3)}
   for actual in ([3]u16{first,second,alternate}) {
    if index+2>len(output) {os.exit(2)}
    expected:=u16(output[index])|u16(output[index+1])<<8;index+=2
    if expected!=actual {fmt.eprintf("Reader mismatch pair=%d side=%d slot=%d alt=%d\n",pair,side,slot,alt);os.exit(3)}
    readers+=1
   }
  }}}
  for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for side in 0..<2 {for slot in 0..<11 {for flags in 0..<4 {
   a:p.Position_Attributes
   for &v,j in a {if profile==0 {v=0} else if profile==1 {v=20} else {v=u8((profile*7+j*11+profile*j*3)%21)}}
   ctx.slot_flags[side][slot]=0xfedcba9800000001
   if flags&1!=0 {ctx.slot_flags[side][slot]|=0x200000}
   initial:=u8((254+profile*23)&255);ctx.counters={initial,initial}
   actual,ok:=m.compute_position_penalty(&ctx,{i8(slot),i8((slot+5)%11),i8(side)},a,u8(1+(profile+slot)%20),flags&2!=0,precision)
   if index+4>len(output) {os.exit(2)}
   expected:=transmute(i16)(u16(output[index])|u16(output[index+1])<<8)
   if !ok || actual!=expected || ctx.counters[0]!=output[index+2] || ctx.counters[1]!=output[index+3] {
    fmt.eprintf("Penalty mismatch pair=%d precision=%d profile=%d side=%d slot=%d flags=%d\n",pair,precision,profile,side,slot,flags);os.exit(3)
   }
   index+=4;penalties+=1
  }}}}}
 }
 if index!=len(output)||offset!=len(bundle) {os.exit(2)}
 fmt.println(count,readers,penalties)
}
