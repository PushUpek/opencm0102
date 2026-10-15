package legacy_match
// Value fields of session record (stride 42735) used by 0x00600A50.
Human_Control_State :: struct {excluded_9ace,blocked_9a01:i32}
// Fixed call 0x00600A50(club,0,1,NULL,0). Valid session indices only.
// Parent traversal is unsupported; it is rejected only when actually needed.
refresh_human_control :: proc(club:Source_Club,limits:Source_Limits,
 states:[]Human_Control_State)->(controlled,ok:bool) {
 if limits.staff<16 || limits.extra_clubs<0 || i64(limits.clubs)<2*i64(limits.extra_clubs) {return false,false}
 if club.has_human && club.human_staff_id>=limits.staff-16 {
  index:=i64(club.human_staff_id)-i64(limits.staff)+16
  if index<0 || index>=i64(len(states)) {return false,false}
  state:=states[int(index)]
  if state.excluded_9ace==0 && state.blocked_9a01==0 {return true,true}
 }
 if club.id>=limits.clubs-limits.extra_clubs {return false,false}
 return false,true
}
