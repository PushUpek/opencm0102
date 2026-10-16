package geometry

Distance_Candidate :: struct {
 slot:i8,
 tactical_word:u16, // Resolved using the original candidate's match/side/slot.
 busy:u8,
 x,y:i8,
}

// 006C3950: twenty entries from the caller-selected side, in original order.
// Coordinates are checked only when read; zero distance returns immediately.
minimum_candidate_distance :: proc(candidates:[20]Distance_Candidate,target_x,target_y:i8,include_busy:u8)->(distance:f32,ok:bool) {
 best:=f32(5000)
 for c in candidates {
  if c.slot<0 || (c.tactical_word&1)!=0 || (include_busy==0 && c.busy!=0) {continue}
  value,valid:=pitch_distance(c.x,c.y,target_x,target_y)
  if !valid {return 0,false}
  if value==0 {return 0,true}
  if value<best {best=value}
 }
 return best,true
}
