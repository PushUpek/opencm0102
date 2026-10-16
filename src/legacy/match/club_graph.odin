package legacy_match
// Indices describe physical581-byte club records; tokens are index+1 (zero=null).
Resolver_Club :: struct {id:i32,human:u32,has_country:bool,country_id:i32}
Resolver_Human :: struct {staff_id:i32,has_club:bool,club_country_88:i32}
Resolver_Session :: struct {excluded_9ace,blocked_9a01:i32,normal_9a05,alternate_9a06:u8}
// 005409B0/0053B3D0, valid initialized databases and non-null country record.
parent_club_index :: proc(country_id:i32,limits:Source_Limits)->(index:i32,ok:bool) {
 value:=i64(country_id)+i64(limits.clubs)-2*i64(limits.extra_clubs)
 if limits.extra_clubs<0 || limits.clubs<0 || value<0 || value>0x7fffffff {return 0,false}
 return i32(value),true
}
// 00600A50: staff identity is carried across parent traversal. On every parent
// step immediate is cleared; skip_exclusions and force retain their values.
resolve_club_control :: proc(clubs:[]Resolver_Club,humans:[]Resolver_Human,states:[]Resolver_Session,root:u32,limits:Source_Limits,skip_exclusions:bool,immediate:u8,human_context:u32=0,force:bool=false)->(controlled,ok:bool) {
 if limits.staff<16 || limits.extra_clubs<0 || i64(limits.clubs)<2*i64(limits.extra_clubs) {return false,false}
 current:=root;human:=human_context;direct:=immediate
 for step in 0..=len(clubs) {
  if current==0 || u64(current)>u64(len(clubs)) {return false,false}
  club:=clubs[int(current)-1]
  if human==0 {human=club.human}
  if club.human!=0 && human==club.human {
   if u64(human)>u64(len(humans)) {return false,false}
   h:=humans[int(human)-1]
   if h.staff_id>=limits.staff-16 {
    index:=i64(h.staff_id)-i64(limits.staff)+16
    if index<0 || index>=i64(len(states)) {return false,false}
    state:=states[int(index)]
    if skip_exclusions || (state.excluded_9ace==0 && state.blocked_9a01==0) {
     if force || direct!=0 {return true,true}
     modern:=i64(club.id)>=i64(limits.clubs)-2*i64(limits.extra_clubs)
     if modern {
      if (!h.has_club || h.club_country_88>=400) && state.alternate_9a06!=0 {return true,true}
     } else if state.normal_9a05!=0 {return true,true}
    }
   }
  }
  if i64(club.id)<i64(limits.clubs)-i64(limits.extra_clubs) {return false,true}
  if !club.has_country {return false,false}
  parent,valid:=parent_club_index(club.country_id,limits)
  if !valid || int(parent)>=len(clubs) {return false,false}
  current=u32(parent)+1;direct=0
 }
 // Original cycles would not terminate; reject them instead of claiming support.
 return false,false
}
source_row_index_graph :: proc(clubs:[]Resolver_Club,humans:[]Resolver_Human,states:[]Resolver_Session,root:u32,alternate:bool,limits:Source_Limits)->(row:i32,ok:bool) {
 controlled,valid:=resolve_club_control(clubs,humans,states,root,limits,true,1)
 if !valid {return 0,false}
 club:=clubs[int(root)-1]
 if controlled && alternate {
  if i64(club.id)>=i64(limits.clubs)-i64(limits.extra_clubs) {return -1,true}
  if club.human==0 || u64(club.human)>u64(len(humans)) {return 0,false}
  human:=humans[int(club.human)-1]
  value:=i64(limits.staff)-i64(human.staff_id)-1+i64(limits.clubs)
  if i64(club.id)>=i64(limits.clubs)-2*i64(limits.extra_clubs) {value+=16}
  if value<0 || value>=i64(limits.clubs)+32 {return 0,false}
  return i32(value),true
 }
 return club.id,true
}
select_source_slot_graph :: proc(clubs:[]Resolver_Club,humans:[]Resolver_Human,states:[]Resolver_Session,root:u32,alternate,missing_is_minus_one:bool,limits:Source_Limits,rows:[]Source_Row,staff_ids:[]i32)->(slot:i8,ok:bool) {
 row,valid:=source_row_index_graph(clubs,humans,states,root,alternate,limits)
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
