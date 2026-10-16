package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
data:[]u8
cursor:int
read_i32 :: proc()->i32 {
 if cursor+4>len(data) {os.exit(2)}
 v:=u32(data[cursor])|u32(data[cursor+1])<<8|u32(data[cursor+2])<<16|u32(data[cursor+3])<<24
 cursor+=4
 return transmute(i32)v
}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 loaded,load_error:=os.read_entire_file(os.args[1],context.allocator);if load_error!=nil {os.exit(1)}
 data=loaded;defer delete(data)
 output,e:=os.read_entire_file(os.args[2],context.allocator);if e!=nil {os.exit(1)};defer delete(output)
 if len(output)!=20 {os.exit(2)}
 limits:=m.Source_Limits{read_i32(),read_i32(),read_i32()}
 count:=int(read_i32());if count<1 || count>1000000 {os.exit(2)}
 ids:=make([]i32,count);defer delete(ids)
 for &id in ids {id=read_i32()}
 rows:=make([]m.Source_Row,int(limits.clubs)+32);defer delete(rows)
 for c in 0..<4 {
  club_id,human_id,present,alternate,row:=read_i32(),read_i32(),read_i32(),read_i32(),read_i32()
  if row<0 || int(row)>=len(rows) || cursor+145>len(data) {os.exit(2)}
  start:=cursor;cursor+=2
  for &index in rows[row].staff_indices {index=read_i32()}
  rows[row].target_id=read_i32();cursor=start+145
  club:=m.Source_Club{id=club_id,has_human=present!=0,human_staff_id=human_id}
  actual_row,valid_row:=m.source_row_index(club,alternate!=0,limits)
  actual_slot,valid_slot:=m.select_source_slot(club,alternate!=0,false,limits,rows,ids)
  off:=c*5
  expected_row:=transmute(i32)(u32(output[off])|u32(output[off+1])<<8|u32(output[off+2])<<16|u32(output[off+3])<<24)
  if !valid_row || !valid_slot || actual_row!=expected_row || actual_slot!=transmute(i8)output[off+4] {
   fmt.eprintf("Live selector mismatch case=%d row=%d/%d slot=%d/%d\n",c,actual_row,expected_row,actual_slot,transmute(i8)output[off+4]);os.exit(3)
  }
 }
 if cursor!=len(data) {os.exit(2)}
 fmt.println("cases=4 comparisons=8 mismatches=0")
}
