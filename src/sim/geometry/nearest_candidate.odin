package geometry

Selection_Subject :: struct {
 identity: u32, // Opaque identity; equality models original pointer comparison.
 x,y: i8,
 tactical_word: u16, // Already resolved by 00717410; value 1 remains unnamed.
}

Selection_Candidate :: struct {
 identity: u32,
 slot: i8,
 busy: u8,
 x,y: i8,
}

// 006C3010: candidates are the 20 entries of the subject's selected side,
// in original order. The caller resolves side and tactical-word pointers.
// Reject only invalid coordinates on paths actually read by the original.
// No PRNG, writes, or inferred interpretation of tactical_word == 1.
is_nearest_candidate :: proc(subject:Selection_Subject,candidates:[20]Selection_Candidate,target_x,target_y:i8)->(nearest:bool,ok:bool) {
 distance,valid:=pitch_distance(subject.x,subject.y,target_x,target_y)
 if !valid {return false,false}
 if distance==0 && subject.tactical_word!=1 {return true,true}
 for candidate in candidates {
  if candidate.slot<0 || candidate.identity==subject.identity || candidate.busy!=0 {continue}
  other,valid:=pitch_distance(candidate.x,candidate.y,target_x,target_y)
  if !valid {return false,false}
  if other<distance || (subject.tactical_word==1 && other==distance) {return false,true}
 }
 return true,true
}
