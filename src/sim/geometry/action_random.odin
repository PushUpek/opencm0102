package geometry
import r "../random"
Action_Random_Input :: struct {previous:Action_Prefix_Input,field13a,field19c:i16,match8ea9:i8}
Action_Random_Result :: struct {prefix:Action_Prefix_Result,random:r.State,draws:r.Draw_Trace,ebp,edi:u32,first_bound,second_bound,first_result,second_result:i32}
// Native0070ED1F..0070ED5F. No player or match writes. EDI retains the
// zero-extended field13A; arithmetic consumes its signed low word.
action_random_continue :: proc(prefix:Action_Prefix_Result,field13a,field19c:i16,match8ea9:i8,precision:r.Precision,table:[]i32)->(out:Action_Random_Result,ok:bool){
 out.prefix=prefix;out.random=prefix.random;out.draws=prefix.draws
 if !prefix.continuation {return out,true}
 out.edi=u32(u16(field13a));out.first_bound=i32(match8ea9)*50
 out.first_result,ok=r.bounded_traced(&out.random,table,out.first_bound,precision,&out.draws,0x70ed3c);if !ok {return out,false}
 out.second_bound=i32(field19c)-i32(transmute(i16)u16(prefix.ebp))+i32(field13a)-out.first_result
 out.second_result,ok=r.bounded_traced(&out.random,table,out.second_bound,precision,&out.draws,0x70ed55);if !ok {return out,false}
 out.ebp=transmute(u32)out.second_result
 return out,true
}
action_random :: proc(input:Action_Random_Input,table:[]i32)->(out:Action_Random_Result,ok:bool){
 prefix,valid:=action_prefix(input.previous,table);if !valid {return out,false}
 return action_random_continue(prefix,input.field13a,input.field19c,input.match8ea9,input.previous.roster.precision,table)
}
