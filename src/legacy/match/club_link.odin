package legacy_match
import p "../../sim/penalty"
Club_Link_Range :: struct {first,second:i32}
Club_Link_Database :: struct {
 staff_limit:i32,
 staff_rows:[]Club_Link_Range,
 links:[]p.Refresh_Link,
 club_ids:[]i32,
 countries:[3]i32,
 aliases:[]Club_Alias_Pair,
}
// 004CF5F0. Direct hits precede alias lookup, whose flag side effects survive.
lookup_club_link :: proc(db:^Club_Link_Database,staff_present:bool,staff_id:i32,club:^Club_Alias_Record)->(index:int,ok:bool) {
 if db==nil {return -1,false}
 if !staff_present || club==nil || staff_id>=db.staff_limit {return -1,true}
 if staff_id<0 || int(staff_id)>=len(db.staff_rows) {return -1,false}
 row:=db.staff_rows[int(staff_id)]
 if row.first<0 {return -1,true}
 if int(row.first)>=len(db.links) {return -1,false}
 first:=int(row.first);second:=int(row.second);id:=transmute(i32)club.id
 if db.links[first].club_id==id {return first,true}
 if second>=0 {
  if second>=len(db.links) {return -1,false}
  if db.links[second].club_id==id {return second,true}
 }
 direction:i32=1
 alias,valid:=club_alias(club,db.countries,db.aliases,&direction,true)
 if !valid {return -1,false}
 if alias.present && direction==0 {
  if u64(alias.index)>=u64(len(db.club_ids)) {return -1,false}
  id=db.club_ids[int(alias.index)]
 }
 if db.links[first].club_id==id {return first,true}
 if second>=0 && db.links[second].club_id==id {return second,true}
 return -1,true
}
// 0053CE90 exposes the low signed byte; upper return bits are unspecified.
club_link_adjustment :: proc(db:^Club_Link_Database,staff_id:i32,club:^Club_Alias_Record,limits:Source_Limits)->(value:i8,ok:bool) {
 if db==nil {return 0,false}
 if club==nil || i64(transmute(i32)club.id)>=i64(limits.clubs)-2*i64(limits.extra_clubs) || staff_id>=db.staff_limit {return 0,true}
 index,valid:=lookup_club_link(db,true,staff_id,club)
 if !valid {return 0,false}
 if index<0 {return 0,true}
 return i8(db.links[index].packed_4f&15)-10,true
}
