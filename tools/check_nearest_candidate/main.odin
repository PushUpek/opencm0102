package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"

fixture :: proc(scenario,sx,sy,tx,ty:int)->(g.Selection_Subject,[20]g.Selection_Candidate) {
 subject:=g.Selection_Subject{identity=1,x=i8(sx),y=i8(sy)}
 if scenario==7 || scenario==10 {subject.tactical_word=1}
 if scenario==8 {subject.tactical_word=2}
 candidates:[20]g.Selection_Candidate
 for &c,i in candidates {c.identity=u32(i+1);c.slot=-1}
 candidates[0].slot=0;candidates[0].x=i8(sx);candidates[0].y=i8(sy)
 index:=1;if scenario==9 {index=19}
 c:=&candidates[index];c.slot=1;c.x=i8(tx);c.y=i8(ty)
 if scenario==0 || scenario==4 || scenario==6 || scenario==11 {c.slot=-1}
 if scenario==2 || scenario==7 || scenario==8 {c.x=i8(sx);c.y=i8(sy)}
 if scenario==3 {c.x=0;if tx<4 {c.x=8};c.y=0;if ty<6 {c.y=11}}
 if scenario==5 {c.busy=1}
 if scenario==10 {c.slot=11}
 return subject,candidates
}

main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(data)!=839808 {os.exit(2)};defer delete(data)
 count:=0
 for mode in 0..<3 {for side in 0..<2 {for scenario in 0..<12 {
  for sy in 0..<12 {for sx in 0..<9 {for ty in 0..<12 {for tx in 0..<9 {
   subject,candidates:=fixture(scenario,sx,sy,tx,ty)
   nearest,ok:=g.is_nearest_candidate(subject,candidates,i8(tx),i8(ty))
   if !ok || u8(nearest)!=data[count] {fmt.eprintf("selection mismatch case=%d mode=%d side=%d scenario=%d\n",count,mode,side,scenario);os.exit(3)}
   count+=1
  }}}}
 }}}
 rejected:=0
 for axis in 0..<6 {for raw in -128..<128 {
  s,c:=fixture(1,4,5,3,6);coords:=[6]i8{4,5,3,6,3,6};coords[axis]=i8(raw)
  s.x=coords[0];s.y=coords[1];c[1].x=coords[4];c[1].y=coords[5]
  _,ok:=g.is_nearest_candidate(s,c,coords[2],coords[3])
  limit:=11;if axis%2==0 {limit=8}
  if ok!=(raw>=0 && raw<=limit) {fmt.eprintln("domain mismatch",axis,raw);os.exit(4)}
  if !ok {rejected+=1}
 }}
 // Invalid coordinates on skipped paths must not reject otherwise valid input.
 skipped:=0
 for reason in 0..<4 {
  s,c:=fixture(1,4,5,4,5);c[1].x=-128;c[1].y=127
  switch reason {case 0:s.tactical_word=0
  case 1:s.tactical_word=1;c[1].slot=-1
  case 2:s.tactical_word=1;c[1].busy=1
  case 3:s.tactical_word=1;c[1].identity=s.identity}
  value,ok:=g.is_nearest_candidate(s,c,4,5);if !ok || !value {os.exit(5)};skipped+=1
 }
 fmt.printf("comparisons=%d rejected=%d skipped=%d mismatches=0\n",count,rejected,skipped)
}
