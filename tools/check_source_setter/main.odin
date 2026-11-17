package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 index:=0;ids:[32]i32;rows:[132]m.Source_Row
 for &id,j in ids {id=i32(j*101-500)}
 alternates:=[3]int{0,1,255}
 for profile in 0..<32 {for path in 0..<7 {for alternate in alternates {for chosen in 0..<20 {for pattern in 0..<25 {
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
  returned,ok:=m.set_source_slot(club,alternate!=0,chosen,{16,100,5},rows[:])
  target:=i32(-12345);if row>=0{target=rows[row].target_id}
  if index+12>len(data){os.exit(2)}
  wanted:[3]i32;for &value,k in wanted{at:=index+k*4;value=transmute(i32)(u32(data[at])|u32(data[at+1])<<8|u32(data[at+2])<<16|u32(data[at+3])<<24)}
  if !ok_row||!ok||([3]i32{row,returned,target})!=wanted{fmt.eprintln("Setter mismatch",profile,path,alternate,chosen,pattern,row,returned,target,wanted);os.exit(3)}
  index+=12
 }}}}}
 if index!=len(data) {os.exit(2)}
 fmt.println(index/12)
}
