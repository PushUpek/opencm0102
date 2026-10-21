package geometry
import n "../numeric"
import r "../random"
Choice_Tactic_One_Input :: struct {tactic:u16,source_side:u8,source_y,source106:i8,distance:u32,quality,context_four,secondary,adjustment:i32,random:r.State,precision:n.Precision}
Choice_Tactic_One_Result :: struct {reached_end,called:bool,raw:i128,bonus,quality,context_four,secondary,adjustment:i32,random:r.State,draws:r.Draw_Trace}
// Exact tactic word 1; nonzero guard draw rejects this candidate entirely.
choice_tactic_one :: proc(input:Choice_Tactic_One_Input,table:[]i32)->(out:Choice_Tactic_One_Result,ok:bool) {
 if !r.valid(input.random,table,input.precision) {return {},false}
 out.quality=input.quality;out.context_four=input.context_four;out.secondary=input.secondary;out.adjustment=input.adjustment;out.random=input.random
 if input.tactic!=1 {out.reached_end=true;return out,true}
 if !position_half(input.source_side,input.source_y) {
  draw,valid:=r.bounded_traced(&out.random,table,100000,input.precision,&out.draws,0x6c7909);if !valid {return {},false};if draw!=0 {return out,true}
 }
 if !position_own_end(input.source_side,input.source_y) {
  raw,value,valid:=n.choice_tactic_one_score(input.distance,input.source106,input.precision);if !valid {return {},false}
  out.called=true;out.raw=raw;out.bonus=value;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)value)
 }
 a:=i32(input.source106)
 out.context_four=transmute(i32)(transmute(u32)out.context_four+transmute(u32)(-2000-5000*a))
 out.secondary=transmute(i32)(transmute(u32)out.secondary+transmute(u32)(-1000-2200*a))
 out.adjustment=transmute(i32)(transmute(u32)out.adjustment+transmute(u32)(-1500*a))
 out.reached_end=true;return out,true
}
