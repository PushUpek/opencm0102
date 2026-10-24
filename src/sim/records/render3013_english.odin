package records
Render_3013_English_Result :: struct {plan:Render_3013_Plan,text:[1024]u8,length,returned_offset:u32}
// Name resolution supplies string arguments in the original template order.
// The renderer plan, grammar and full text buffers are computed independently.
render_3013_english :: proc(input:Render_3013_Input,args:[3][]u8,language:i32)->(out:Render_3013_English_Result,ok:bool){
 out.plan,ok=render_3013_plan(input);if !ok {return out,false}
 out.text,out.length,out.returned_offset,ok=localization_english_multi(out.plan.template_key,args,language)
 return out,ok
}
