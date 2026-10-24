package geometry
Decision_Execution_Random_Result :: struct {previous:Decision_Execution_Prefix_Result,action:Action_Random_Result}
// Continuous dispatcher -> original action prefix -> two further RNG calls.
// Stops0070ED5F before preparation/call of006C87E0.
decision_execution_random :: proc(input:Decision_Execution_Prefix_Input,match8ea9:i8,table:[]i32)->(out:Decision_Execution_Random_Result,ok:bool){
 out.previous,ok=decision_execution_prefix(input,table);if !ok {return out,false}
 if !out.previous.action_called {return out,true}
 config:=input.previous.previous.previous.previous.previous.choice
 source:=out.previous.players[config.subject]
 field13a:=i16(u16(source[0x13a])|u16(source[0x13b])<<8)
 field19c:=i16(u16(source[0x19c])|u16(source[0x19d])<<8)
 out.action,ok=action_random_continue(out.previous.action,field13a,field19c,match8ea9,config.precision,table)
 return out,ok
}
