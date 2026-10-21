package geometry
import r "../random"

Decision_Score_Margin_Input :: struct {
 side:u8,
 match_byte:u8,
 has_match:bool,
 slot:i8,
 tactics:[2][11]u16,
 record5b:i8,
 source100:u8,
 frame:[768]u8,
 random:r.State,
 precision:r.Precision,
}
Decision_Score_Margin_Result :: struct {frame:[768]u8,source100:u8,random:r.State,draws:r.Draw_Trace,adjusted:bool}
// 007116A7..00711761. All score operations wrap as x86 dwords. Role is
// independently read from the source slot; only exact word 1 suppresses RNG.
decision_score_margin :: proc(input:Decision_Score_Margin_Input,table:[]i32)->(out:Decision_Score_Margin_Result,ok:bool) {
 if input.side>1 || !input.has_match || !r.valid(input.random,table,input.precision) {return {},false}
 out.frame=input.frame;out.source100=input.source100;out.random=input.random
 delta:=i32(i8(input.frame[0x4b]))-i32(i8(input.frame[0x4a]))
 adjustment:=delta
 if input.match_byte!=5 {if delta>= -2 {return out,true};adjustment+=2}
 d_put32(&out.frame,0x10,d_get32(input.frame,0x10)+transmute(u32)(3000*adjustment))
 d_put32(&out.frame,0x30,d_get32(input.frame,0x30)*2);out.adjusted=true
 if input.match_byte!=5 {return out,true}
 state:Role_State;state.tactics=input.tactics
 word:=role_word(&state,{slot=input.slot,side=i8(input.side)},input.slot)
 if word==1 {return out,true}
 draw,valid:=r.bounded_traced(&out.random,table,2*(3*delta+i32(input.record5b)),input.precision,&out.draws,0x711714)
 if !valid {return {},false}
 if draw<1 {out.source100-=1}
 return out,true
}
Decision_Score_Margin_Step_Input :: struct {previous:Decision_Action_Step_Input,match_bytes:[2]u8,record5b:i8}
Decision_Score_Margin_Step_Result :: struct {previous:Decision_Action_Step_Result,margin:Decision_Score_Margin_Result,players:[40][446]u8}
decision_score_margin_step :: proc(input:Decision_Score_Margin_Step_Input,table:[]i32)->(out:Decision_Score_Margin_Step_Result,ok:bool) {
 previous,valid:=decision_action_step(input.previous,table);if !valid {return {},false}
 config:=input.previous.previous.choice;source:=previous.action.players[config.subject];side:=source[0x27]
 if side>1 {return {},false}
 margin,margin_ok:=decision_score_margin({side=side,match_byte=input.match_bytes[side],has_match=choice_u32(source,0x19e)!=0,slot=i8(source[0x19]),tactics=config.tactics,record5b=input.record5b,source100=source[0x100],frame=previous.action.frame,random=previous.action.random,precision=config.precision},table)
 if !margin_ok {return {},false}
 out.previous=previous;out.margin=margin;out.players=previous.action.players;out.players[config.subject][0x100]=margin.source100
 return out,true
}
