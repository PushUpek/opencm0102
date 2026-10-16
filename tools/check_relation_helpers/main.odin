package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=4096*8*3*4*4 {os.exit(2)}
 index:=0
 for mask in 0..<4096 {for variant in 0..<8 {for target in 0..<3 {
  slots:[12]u32
  for &slot,i in slots {if mask&(1<<uint(i))!=0 {slot=1} else if variant&4==0 {slot=2}}
  relations:=p.Working_Relations{[3]u32{slots[0],slots[1],slots[2]},[3]u32{slots[3],slots[4],slots[5]},[3]u32{slots[6],slots[7],slots[8]},[3]u32{slots[9],slots[10],slots[11]}}
  rp:=&relations;if variant&2!=0 {rp=nil}
  for group in 0..<4 {
   actual:=p.working_relation_matches(variant&1==0,rp,u32(target),p.Working_Relation_Group(group))
   expected:=data[index]!=0
   if data[index+1]!=0 || data[index+2]!=0 || data[index+3]!=0 || actual!=expected {fmt.eprintf("Mismatch mask=%d variant=%d target=%d group=%d\n",mask,variant,target,group);os.exit(3)}
   index+=4
  }
 }}}
 fmt.println(index/4)
}
