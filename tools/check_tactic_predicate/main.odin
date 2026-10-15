package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=2*2*11*65536*2 {os.exit(2)}
 index:=0
 for side in 0..<2 {for half in 0..<2 {for slot in 0..<11 {for raw in 0..<65536 {
  context_value:m.Position_Context
  for s in 0..<2 {for i in 0..<11 {
   mask:u16;if s!=side {mask=0x880;if raw&1!=0 {mask=0x884}}
   context_value.tactics[s].first[i]=mask;context_value.tactics[s].second[i]=mask
  }}
  if half==0 {context_value.tactics[side].first[slot]=u16(raw)} else {context_value.tactics[side].second[slot]=u16(raw)}
  direct:=t.tactic_predicate_5b8dc0(&context_value.tactics[side])
  selected,ok:=m.opponent_tactic_predicate(&context_value,i8(1-side))
  if !ok || u8(direct)!=data[index] || u8(selected)!=data[index+1] {fmt.eprintf("Predicate mismatch side=%d half=%d slot=%d mask=%x actual=%v/%v expected=%d/%d\n",side,half,slot,raw,direct,selected,data[index],data[index+1]);os.exit(3)}
  index+=2
 }}}}
 fmt.println(index)
}
