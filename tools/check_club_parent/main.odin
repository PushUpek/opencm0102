package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*3*32*16*8 {os.exit(2)};index:=0
 for clubs in ([3]int{10,100,200}) {for extra in ([3]int{0,1,5}) {for country in 0..<32 {for pattern in 0..<16 {
  ids:=[16]int{-2147483648,-1,0,clubs-extra-1,clubs-extra,clubs-extra+1,clubs-2*extra-1,clubs-2*extra,clubs-2*extra+1,clubs,2147483647,89,90,94,95,99}
  parent,ok:=m.parent_club_index(i32(country),{32,i32(clubs),i32(extra)});if !ok {os.exit(3)}
  for value in ([2]u32{u32(ids[pattern]>=clubs-extra),u32(parent)}) {expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4;if value!=expected {os.exit(4)}}
 }}}}
 fmt.println(index/8)
}
