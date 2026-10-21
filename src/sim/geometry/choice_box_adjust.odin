package geometry
import n "../numeric"
Choice_Box_Input :: struct {state:Role_State,subject,candidate:u8,match_side:u8,source_x,source_y:i8,target_own_box:bool,distance:u32,source106:i8,quality:i32,precision:n.Precision}
Choice_Box_Result :: struct {quality:i32,source_box,source_word_one,near_penalty:bool,numeric:n.Choice_Box_Values}
choice_box_adjust :: proc(input:Choice_Box_Input)->(out:Choice_Box_Result,ok:bool) {
 if input.subject>=40 || input.candidate>=40 || input.match_side>1 {return {},false}
 state:=input.state;subject:=state.players[input.subject];candidate:=state.players[input.candidate]
 if subject.side<0 || subject.side>1 {return {},false}
 word:=role_word(&state,subject,subject.slot)
 out.quality=input.quality;out.source_word_one=word==1
 if out.source_word_one {out.quality=transmute(i32)(transmute(u32)out.quality-1000)}
 out.source_box=position_box_target(input.match_side,input.source_x,input.source_y)
 out.near_penalty=out.source_box && transmute(f32)input.distance<2 && subject.has_match!=0 && word==1 && position_half(u8(candidate.side),candidate.y)
 if out.near_penalty {out.quality=transmute(i32)(transmute(u32)out.quality-2000)}
 values,valid:=n.choice_box_values(out.source_box,input.target_own_box,input.distance,input.source106,input.precision);if !valid {return {},false}
 out.numeric=values;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)values.square-transmute(u32)values.linear)
 return out,true
}
