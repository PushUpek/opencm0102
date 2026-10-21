package geometry
import n "../numeric"
Choice_Pressure_Result :: struct {numeric:n.Choice_Pressure_Values,context_four,secondary:i32}
choice_pressure_adjust :: proc(neighbor_distance:u32,attack_box,moved:bool,source106,source10b:i8,field_ad,coefficient:u32,context_four:i32,p:n.Precision)->(out:Choice_Pressure_Result,ok:bool) {
 out.context_four=context_four
 values,valid:=n.choice_pressure_values(transmute(f32)neighbor_distance>1.5 && !attack_box,moved,source106,source10b,field_ad,coefficient,p);if !valid {return {},false}
 out.numeric=values;out.context_four=transmute(i32)(transmute(u32)context_four+transmute(u32)values.first);out.secondary=values.second
 return out,true
}
