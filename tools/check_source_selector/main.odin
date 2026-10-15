package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 index:=0;ids:[32]i32;rows:[132]m.Source_Row
 for &id,j in ids {id=i32(j*101-500)}
 alternates:=[3]int{0,1,255};fallbacks:=[4]int{0,1,-1,-2147483648}
 for profile in 0..<32 {for path in 0..<7 {for alternate in alternates {for fallback in fallbacks {for pattern in 0..<25 {
  club:=m.Source_Club{id=3,has_human=path!=0&&path!=5,human_staff_id=i32(profile)}
  switch path {case 2:club.id=90;case 3:club.id=95;case 4:club.human_staff_id = -1;case 5:club.id=4;case 6:club.id=94}
  for &r,row in rows {
   target_index:=row%32;if pattern==24 {target_index=0};other:=(target_index+1)%32;r.target_id=ids[target_index]
   for &v,slot in r.staff_indices {
    v=i32(other);if pattern==21 {v = -1}
    if pattern<20 && slot==(pattern+row)%20 {v=i32(target_index)}
    if pattern==22 && (slot==0||slot==19) {v=i32(target_index)}
    if pattern==23 && slot==19 {v=i32(target_index)}
    if pattern==24 && slot==0 {v=0}
   }
  }
  row,ok_row:=m.source_row_index(club,alternate!=0,{16,100,5})
  slot,ok:=m.select_source_slot(club,alternate!=0,fallback!=0,{16,100,5},rows[:],ids[:])
  if index+5>len(data) {os.exit(2)}
  expected:=transmute(i32)(u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24)
  if !ok_row||!ok||row!=expected||slot!=transmute(i8)data[index+4] {fmt.eprintf("Selection mismatch profile=%d path=%d alt=%d fallback=%d pattern=%d row=%d/%d slot=%d/%d\n",profile,path,alternate,fallback,pattern,row,expected,slot,transmute(i8)data[index+4]);os.exit(3)}
  index+=5
 }}}}}
 if index!=len(data) {os.exit(2)}
 fmt.println(index/5)
}
