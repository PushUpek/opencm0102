package penalty

// 006EEAE4..006EEBD9, after resolving the selected player's staff identity.
working_selected_relation :: proc(values:[34]f32,active:bool,relations:^Working_Relations,target:u32,staff5b:i8,p:Precision)->(r:[34]f32,ok:bool) {
 // Reuse the already verified own-manager branch with all earlier targets null.
 x:=Working_Relation_Context{active=active,relations=relations,staff5b=staff5b,managers={target,0}}
 return working_relation_corrections(values,x,p)
}
