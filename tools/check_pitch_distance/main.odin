package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(data)!=34992*4 {os.exit(2)};defer delete(data)
 count:=0
 for mode in 0..<3 {for y in 0..<12 {for x in 0..<9 {for ty in 0..<12 {for tx in 0..<9 {
  value,ok:=g.pitch_distance(i8(x),i8(y),i8(tx),i8(ty))
  if !ok || transmute(u32)value!=u32le(data[count*4:]) {fmt.eprintf("geometry mismatch mode=%d x=%d y=%d tx=%d ty=%d\n",mode,x,y,tx,ty);os.exit(3)}
  count+=1
 }}}}}
 rejected:=0
 for axis in 0..<4 {for raw in -128..<128 {
  coords:=[4]i8{4,5,4,5};coords[axis]=i8(raw)
  _,ok:=g.pitch_distance(coords[0],coords[1],coords[2],coords[3])
  limit:=11;if axis==0 || axis==2 {limit=8}
  expected:=raw>=0 && raw<=limit
  if ok!=expected {os.exit(4)}
  if !ok {rejected+=1}
 }}
 fmt.printf("comparisons=%d rejected=%d mismatches=0\n",count,rejected)
}
