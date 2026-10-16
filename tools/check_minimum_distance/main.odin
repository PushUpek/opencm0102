package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fixture :: proc(scenario,sx,sy,tx,ty:int)->[20]g.Distance_Candidate {
 candidates:[20]g.Distance_Candidate
 for &c in candidates {c.slot=-1}
 index:=0;if scenario==9 {index=19}
 c:=&candidates[index];c.slot=0;c.x=i8(sx);c.y=i8(sy)
 switch scenario {
 case 0:c.slot=-1
 case 2:c.tactical_word=1
 case 3:c.tactical_word=2
 case 4:c.tactical_word=3
 case 5:c.busy=1
 case 6:c.tactical_word=256
 case 7:c.tactical_word=257
 case 8:candidates[1]=g.Distance_Candidate{slot=1,x=i8(tx),y=i8(ty)}
 case 10:c.slot=11 // Getter returns zero outside tactical slots 0..10.
 case 11:c.tactical_word=0 // Getter returns zero for null player match.
 }
 return candidates
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=2519424*4 {os.exit(2)};defer delete(raw)
 count:=0;flags:=[3]u8{0,1,255}
 for mode in 0..<3 {for side in 0..<2 {for scenario in 0..<12 {for flag in flags {
  for sy in 0..<12 {for sx in 0..<9 {for ty in 0..<12 {for tx in 0..<9 {
   c:=fixture(scenario,sx,sy,tx,ty)
   value,ok:=g.minimum_candidate_distance(c,i8(tx),i8(ty),flag)
   if !ok || transmute(u32)value!=u32le(raw[count*4:]) {fmt.eprintf("minimum mismatch case=%d mode=%d side=%d scenario=%d flag=%d\n",count,mode,side,scenario,flag);os.exit(3)}
   count+=1
  }}}}
 }}}}
 rejected:=0
 for axis in 0..<4 {for n in -128..<128 {
  c:=fixture(1,4,5,3,6);v:=[4]i8{4,5,3,6};v[axis]=i8(n);c[0].x=v[0];c[0].y=v[1]
  _,ok:=g.minimum_candidate_distance(c,v[2],v[3],0)
  limit:=11;if axis%2==0 {limit=8}
  if ok!=(n>=0 && n<=limit) {os.exit(4)}
  if !ok {rejected+=1}
 }}
 skipped:=0
 for reason in 0..<5 {
  c:=fixture(1,4,5,3,6);c[0].x=-128;c[0].y=127
  tx,ty:=i8(-128),i8(127);want:=f32(5000)
  switch reason {
  case 0:c[0].slot=-1
  case 1:c[0].tactical_word=1
  case 2:c[0].busy=1
  case 3:c[0].tactical_word=257
  case 4:c[1]=c[0];c[0].x=3;c[0].y=6;tx=3;ty=6;want=0
  }
  value,ok:=g.minimum_candidate_distance(c,tx,ty,0)
  if !ok || value!=want {os.exit(5)};skipped+=1
 }
 fmt.printf("comparisons=%d rejected=%d skipped=%d mismatches=0\n",count,rejected,skipped)
}
