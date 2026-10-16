package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fixture :: proc(side,scenario,sx,sy,tx,ty:int)->[2][20]g.Distance_Candidate {
 sides:[2][20]g.Distance_Candidate
 for &team in sides {for &c in team {c.slot=-1}}
 other:=1-side;index:=0;if scenario==9 {index=19}
 c:=&sides[other][index];c.slot=0;c.x=i8(sx);c.y=i8(sy)
 switch scenario {
 case 0:c.slot=-1
 case 2:c.tactical_word=1
 case 3:c.tactical_word=2
 case 4:c.tactical_word=3
 case 5:c.busy=1
 case 6:c.tactical_word=256
 case 7:c.tactical_word=257
 case 8:sides[other][1]=g.Distance_Candidate{slot=1,x=i8(tx),y=i8(ty)}
 case 10:c.slot=11
 case 11:c.tactical_word=0
 case 12:for &p in sides[other] {p.slot=0;p.x=i8(tx);p.y=i8(ty)}
 }
 return sides
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=909792*5 {os.exit(2)};defer delete(raw)
 count:=0
 for mode in 0..<3 {for side in 0..<2 {for scenario in 0..<13 {
  for sy in 0..<12 {for sx in 0..<9 {for ty in 0..<12 {for tx in 0..<9 {
   sides:=fixture(side,scenario,sx,sy,tx,ty)
   result,ok:=g.prepare_opponent_spatial_queries(i8(side),i8(tx),i8(ty),sides)
   if !ok || result.distance_bits!=u32le(raw[count*5:]) || result.weight!=raw[count*5+4] {fmt.eprintf("spatial mismatch case=%d mode=%d side=%d scenario=%d\n",count,mode,side,scenario);os.exit(3)}
   count+=1
  }}}}
 }}}
 // Word 3 is excluded by minimum's low-bit rule but counted by exact-word rule.
 sides:=fixture(0,4,4,5,4,5)
 result,ok:=g.prepare_opponent_spatial_queries(0,4,5,sides)
 if !ok || result.distance_bits!=0x459c4000 || result.weight!=3 {os.exit(4)}
 _,ok=g.prepare_opponent_spatial_queries(-1,4,5,sides);if ok {os.exit(4)}
 _,ok=g.prepare_opponent_spatial_queries(2,4,5,sides);if ok {os.exit(4)}
 fmt.printf("cases=%d comparisons=%d mismatches=0\n",count,count*2)
}
