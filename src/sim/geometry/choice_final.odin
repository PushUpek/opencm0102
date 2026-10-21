package geometry
import n "../numeric"
import r "../random"
Choice_Relations :: struct {present:bool,positive,negative:[3]u32}
Choice_Final_Input :: struct {selector,state:i8,cross:bool,target_x,target_y:i8,distance,field_d9,field_e9:u32,quality,four,context_score,adjustment,secondary,first,second:i32,corridor:u8,source_trait:i8,source_record,candidate_record:u32,relations:Choice_Relations,random:r.State,precision:n.Precision}
Choice_Final_Result :: struct {rejected,positive_relation:bool,corridor:i8,four,context_score,adjustment,secondary,quality:i32,selection:Choice_Action_Select_Result,random:r.State,draws:r.Draw_Trace}
// 006C8257..006C86E9, stopping before caller winner reduction.
choice_final :: proc(input:Choice_Final_Input,table:[]i32)->(out:Choice_Final_Result,ok:bool) {
 if input.source_record==0 || !r.valid(input.random,table,input.precision) {return {},false}
 out.random=input.random;out.quality=input.quality
 count,valid:=r.bounded_traced(&out.random,table,i32(i8(input.corridor)),input.precision,&out.draws,0x6c825d);if !valid {return {},false};out.corridor=i8(count)
 square:=i32(out.corridor)*i32(out.corridor)
 wrap_add :: proc(a,b:i32)->i32 {return transmute(i32)(transmute(u32)a+transmute(u32)b)}
 out.secondary=wrap_add(input.secondary,-155*square);out.context_score=wrap_add(input.context_score,-500*square);out.adjustment=wrap_add(input.adjustment,-155*square);out.four=wrap_add(input.four,-25*square)
 draw,draw_ok:=r.bounded_traced(&out.random,table,i32(input.source_trait)+1,input.precision,&out.draws,0x6c82c2);if !draw_ok {return {},false}
 if draw==0 && input.candidate_record!=0 && input.relations.present {
  for record in input.relations.negative {if record==input.candidate_record {out.rejected=true;return out,true}}
  for record in input.relations.positive {if record==input.candidate_record {out.positive_relation=true;out.quality=wrap_add(out.quality,1000);break}}
 }
 selection,selection_ok:=choice_action_select({selector=input.selector,state=input.state,cross=input.cross,target_x=input.target_x,target_y=input.target_y,distance=input.distance,field_d9=input.field_d9,field_e9=input.field_e9,quality=out.quality,four=out.four,context_score=out.context_score,adjustment=out.adjustment,secondary=out.secondary,first=input.first,second=input.second,precision=input.precision});if !selection_ok {return {},false}
 out.selection=selection;return out,true
}
