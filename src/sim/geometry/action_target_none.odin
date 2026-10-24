package geometry
// Full 006C87E0 only for a blocked source or a bucket without an eligible
// player. Eligible candidates require the scoring port and are rejected here.
Action_Target_None_Config :: struct {x,y,count:i8,blocked_cache:u8,candidate19,candidate2b:[11]i8}
Action_Target_None_Result :: struct {previous:Action_Random_Result,helper_called,blocked:bool,visited:u32,target:u32,local_frame:[56]u8,frame_known:[56]bool}
action_target_none_continue :: proc(previous:Action_Random_Result,config:Action_Target_None_Config,phase:i8)->(out:Action_Target_None_Result,ok:bool){
 out.previous=previous;out.local_frame=previous.prefix.local_frame;out.frame_known=previous.prefix.frame_known
 if !previous.prefix.continuation {return out,true}
 if config.blocked_cache>2 || config.x<0 || config.x>8 || config.y<0 || config.y>11 || config.count>11 {return out,false}
 out.helper_called=true;out.blocked=phase== -1&&config.blocked_cache!=0
 if !out.blocked && config.count>0 {for j in 0..<int(config.count) {if config.candidate19[j]>=0 && config.candidate2b[j]<2 {return out,false};out.visited+=1}}
 out.local_frame[0x2c]=0;out.frame_known[0x2c]=true
 // Caller local+2C is the sole output written on these paths; source side is
 // read through original00714D30. All candidates in this domain fail +19/+2B.
 return out,true
}
action_target_none :: proc(input:Action_Random_Input,config:Action_Target_None_Config,table:[]i32)->(out:Action_Target_None_Result,ok:bool){
 previous,valid:=action_random(input,table);if !valid {return out,false}
 return action_target_none_continue(previous,config,input.match8ea9)
}
