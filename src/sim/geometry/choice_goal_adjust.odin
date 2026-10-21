package geometry

Choice_Goal_Input :: struct {initial:Choice_Initial_Input,blocked_count:i8,current_angle,target_angle:i16,subject_flags:u64}
Choice_Goal_Result :: struct {initial:Choice_Initial_Result,called:bool,goal:u8,bound_score,quality_score:i32}
// 006C6EF0..006C6FC6. Goal geometry belongs to the candidate, but bit 32
// belongs to match+F582 (the subject). Integer operations retain x86 wrapping.
choice_goal_adjust :: proc(input:Choice_Goal_Input)->(out:Choice_Goal_Result,ok:bool) {
 initial,valid:=choice_initial(input.initial);if !valid {return {},false}
 out.initial=initial;out.bound_score=initial.bound_score;out.quality_score=initial.quality_score
 c:=input.initial.state.players[input.initial.candidate]
 if position_half(u8(c.side),c.y) {return out,true}
 goal,goal_ok:=goal_predicate({state=input.initial.state,subject_index=input.initial.candidate,blocked_count=input.blocked_count,current_angle=input.current_angle,target_angle=input.target_angle,precision=input.initial.precision});if !goal_ok {return {},false}
 out.called=true;out.goal=goal.value
 delta:i32
 switch goal.value {case 1:delta=2000;case 2:delta=4000}
 if input.subject_flags&(u64(1)<<32)!=0 {if delta==0 {delta=500}else{delta*=2}}
 out.bound_score=transmute(i32)(transmute(u32)out.bound_score-u32(delta))
 out.quality_score=transmute(i32)(transmute(u32)out.quality_score+u32(delta))
 return out,true
}
