package geometry

Choice_Reduction :: struct {
 score:i32,
 outputs:[4]u8, // action, moved, target x, target y
 candidate_token:u32, // roster index+1, zero means no winner
}
// Original 006C86E4..006C872C: signed action guard, then strict signed score
// comparison. A tie preserves the earlier winner and all four output bytes.
// Candidate scoring and the initial two RNG draws remain caller work.
choice_consider :: proc(state:^Choice_Reduction,candidate:u8,outputs:[4]u8,score:i32)->(accepted,ok:bool) {
 if candidate>=40 {return false,false}
 if i8(outputs[0])<0 || score<=state.score {return false,true}
 state.score=score;state.outputs=outputs;state.candidate_token=u32(candidate)+1
 return true,true
}
