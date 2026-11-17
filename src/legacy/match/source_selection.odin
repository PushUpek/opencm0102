package legacy_match
Source_Row :: struct {staff_indices:[20]i32,target_id:i32}
Source_Club :: struct {id:i32,has_human,has_parent:bool,human_staff_id:i32}
Source_Limits :: struct {staff,clubs,extra_clubs:i32}
//00897760, valid club and roster slot. The stored target is the raw source
// row index value, rather than a staff ID resolved through another table.
set_source_slot :: proc(club:Source_Club,alternate:bool,slot:int,limits:Source_Limits,rows:[]Source_Row)->(returned:i32,ok:bool){
 if slot<0||slot>=20{return 0,false}
 row,valid:=source_row_index(club,alternate,limits);if !valid{return 0,false}
 if row== -1{return 0,true}
 if row<0||int(row)>=len(rows){return 0,false}
 value:=rows[row].staff_indices[slot];if value== -1{return 0,true}
 rows[row].target_id=value
 return 1,true
}
// 0x008982B0 with its fixed 0x00600A50(club,1,1,NULL,0) call.
// Parent-chain traversal is explicitly unsupported until its resolver is ported.
source_row_index :: proc(club:Source_Club,alternate:bool,limits:Source_Limits)->(row:i32,ok:bool) {
 managed:=club.has_human && club.human_staff_id>=limits.staff-16
 affiliate:=club.id>=limits.clubs-limits.extra_clubs
 if !managed && affiliate && club.has_parent {return 0,false}
 if managed && alternate {
  if affiliate {return -1,true}
  row=limits.staff-club.human_staff_id-1+limits.clubs
  if club.id>=limits.clubs-2*limits.extra_clubs {row+=16}
  if row<0 || row>=limits.clubs+32 {return 0,false}
  return row,true
 }
 if !managed && affiliate {return 0,false}
 return club.id,true
}
// 0x00897590, valid non-null club and in-range staff records only.
select_source_slot :: proc(club:Source_Club,alternate,missing_is_minus_one:bool,
 limits:Source_Limits,rows:[]Source_Row,staff_ids:[]i32)->(slot:i8,ok:bool) {
 row,valid:=source_row_index(club,alternate,limits)
 if !valid {return 0,false}
 if row == -1 {return 0,true}
 if row<0 || int(row)>=len(rows) {return 0,false}
 r:=rows[int(row)]
 for index,slot_index in r.staff_indices {
  if index == -1 {continue}
  if index<0 || int(index)>=len(staff_ids) {return 0,false}
  if staff_ids[int(index)]==r.target_id {return i8(slot_index),true}
 }
 if missing_is_minus_one {return -1,true}
 return 0,true
}
