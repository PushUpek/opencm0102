package records
import n "../numeric"
import rng "../random"

Parent_Event_Prefix_Input :: struct {
 source_present,aux_present:bool,source_id,count:i32,
 flag:u8,words:[3]i16, // Original write order: source61+B,+9,+D.
 precision:n.Precision,
}
Parent_Event_Prefix_Result :: struct {
 flag:u8,words:[3]i16,integers:[3]i32,extended:[3][10]u8,
 trace:rng.Draw_Trace,updated:bool,
}
// Bounded419840..41994E checkpoint only. The club/relations/date/list/419AD0
// continuation is deliberately not treated as an implemented or completed call.
parent_event_prefix :: proc(input:Parent_Event_Prefix_Input,state:^rng.State,table:[]i32)->(out:Parent_Event_Prefix_Result,ok:bool){
 out.flag=input.flag;out.words=input.words
 if !input.source_present || !input.aux_present || input.source_id>=input.count {return out,true}
 if input.source_id<0 || input.source_id>=8 {return out,false}
 if input.flag&1!=0 {return out,true}
 out.flag|=1
 sites:=[3]u32{0x4198b1,0x4198e6,0x41991b}
 for j in 0..<3 {
  draw,draw_ok:=rng.bounded_traced(state,table,41,input.precision,&out.trace,sites[j]);if !draw_ok {return out,false}
  value,integer,extended,value_ok:=n.parent_event_decay_value(out.words[j],draw,input.precision);if !value_ok {return out,false}
  out.words[j]=value;out.integers[j]=integer;out.extended[j]=extended
 }
 out.updated=true
 return out,true
}
