package geometry
import n "../numeric"
Choice_Cross_Input :: struct {source_side,match_side:u8,source_x,source_y,target_x,target_y,candidate_x,source106:i8,source_flags:u64,candidate_ad,source8d,source_e1:u32,quality,context_four,adjustment,context_score:i32,precision:n.Precision}
Choice_Cross_Result :: struct {cross:bool,numeric:n.Choice_Cross_Values,quality,context_four,adjustment,context_score:i32}
choice_cross_adjust :: proc(input:Choice_Cross_Input)->(out:Choice_Cross_Result,ok:bool) {
 if input.source_side>1 || input.match_side>1 {return {},false}
 out.cross=angle_box_test(input.source_side,input.source_x,input.source_y,input.target_x,input.target_y)
 values,valid:=n.choice_cross_values(out.cross,input.source_flags&(u64(1)<<34)!=0,input.source106,input.candidate_ad,input.source8d,input.source_e1,input.precision);if !valid {return {},false}
 out.numeric=values;out.quality=input.quality;out.context_four=input.context_four;out.adjustment=input.adjustment;out.context_score=input.context_score
 if out.cross {out.context_four=transmute(i32)(transmute(u32)out.context_four-2000);out.adjustment=transmute(i32)(transmute(u32)out.adjustment-2000);out.context_score=transmute(i32)(transmute(u32)out.context_score-2000)}
 flags:=input.source_flags;x:=input.candidate_x;side:=input.match_side
 bonus:i32
 if flags&0x40!=0 && (side==0 && x<=2 || side==1 && x>=6) {bonus+=1000}
 if flags&0x100!=0 && (side==0 && x>=6 || side==1 && x<=2) {bonus+=1000}
 if flags&0x80!=0 && !position_wide(x) && !out.cross {bonus+=1000}
 out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)bonus)
 return out,true
}
