package records
Render_3013_Translated_Result :: struct {plan:Render_3013_Plan,text:[1024]u8,length,language_id:u32}
// Six one-name templates. The supplied name is resolved by the caller; GUI
// allocation is outside this API. Resource byte encoding is preserved.
render_3013_translated :: proc(input:Render_3013_Input,name,data:[]u8,ordinal:u32)->(out:Render_3013_Translated_Result,ok:bool){
 out.plan,ok=render_3013_plan(input);if !ok {return out,false}
 key_prefix:string="<%s - Player Name (eg. Collymore)>"
 english,key_ok:=localization_plain_3013(out.plan.template_key,transmute([]u8)key_prefix);if !key_ok {return out,false}
 key,zok:=ldb_z(english[:]);if !zok {return out,false}
 record,found,valid:=language_ldb_lookup(data,key,ordinal);if !valid||!found {return out,false}
 out.language_id=record.language_id
 out.text,out.length,ok=localization_translated_headline(record,name)
 return out,ok
}
