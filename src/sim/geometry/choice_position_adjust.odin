package geometry
import n "../numeric"
Choice_Position_Input :: struct {manager:Choice_Manager_Result,candidate_side:u8,candidate_x,candidate_y:i8,subject_side:u8,subject_y:i8,subject_flags:u64,match_tactic:u32,field99,field_e5,field_c1:u32,precision:n.Precision}
Choice_Position_Result :: struct {context_score,context_times_minus_four,numeric_adjustment:i32,box:bool,numeric:n.Choice_Position_Values,tactical_branch:u8}
// Full 006C711A..006C723B. Branch 0 skipped, 1 (-1000,+1000),
// 2 (-750,+500), 3 (+250,-250). Flag bit 0 selects match tactics exclusively.
choice_position_adjust :: proc(input:Choice_Position_Input)->(out:Choice_Position_Result,ok:bool) {
 if input.candidate_side>1 || input.subject_side>1 || input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 out.context_score=input.manager.context_score;out.context_times_minus_four=input.manager.context_score_times_minus_four;out.numeric_adjustment=input.manager.numeric_adjustment
 out.box=position_box_target(u8(input.candidate_side==0),input.candidate_x,input.candidate_y)
 if out.box {
  v,valid:=n.choice_position_values(input.field99,input.field_e5,input.field_c1,input.precision);if !valid {return {},false};out.numeric=v
  out.context_score=transmute(i32)(transmute(u32)out.context_score+transmute(u32)v.delta)
  out.numeric_adjustment=transmute(i32)(transmute(u32)out.numeric_adjustment+transmute(u32)v.delta)
 }
 if position_end(input.subject_side,input.subject_y) {return out,true}
 mask:u32
 if input.subject_flags&1!=0 {mask=input.match_tactic}else{
  if input.subject_flags&0x10!=0 {mask=8}else if input.subject_flags&8!=0 {mask=4}else if input.subject_flags&4!=0 {mask=2}
 }
 change_context,change_four:i32
 if mask&8!=0 {out.tactical_branch=1;change_context= -1000;change_four=1000
 }else if mask&4!=0 {out.tactical_branch=2;change_context= -750;change_four=500
 }else if mask&2!=0 {out.tactical_branch=3;change_context=250;change_four= -250}
 out.context_score=transmute(i32)(transmute(u32)out.context_score+transmute(u32)change_context)
 out.context_times_minus_four=transmute(i32)(transmute(u32)out.context_times_minus_four+transmute(u32)change_four)
 return out,true
}
