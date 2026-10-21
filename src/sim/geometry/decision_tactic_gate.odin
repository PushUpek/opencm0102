package geometry
import r "../random"

Decision_Tactic_Gate_Input :: struct {
 opponent_tactic:u32,
 side:u8,
 x,y,attribute:i8,
 bl:u8,
 frame:[768]u8,
 random:r.State,
 precision:r.Precision,
}
Decision_Tactic_Gate_Result :: struct {frame:[768]u8,bl:u8,random:r.State,draws:r.Draw_Trace,adjusted:bool}
// Actual 00711370..00711442. Both penalty boxes suppress adjustment, even
// though the first test uses source side and the second uses the opposite side.
// The RNG occurs before positional checks, even when signed attribute <= 0.
decision_tactic_gate :: proc(input:Decision_Tactic_Gate_Input,table:[]i32)->(out:Decision_Tactic_Gate_Result,ok:bool) {
 if input.side>1 || !r.valid(input.random,table,input.precision) {return {},false}
 out.frame=input.frame;out.bl=input.bl;out.random=input.random
 if input.opponent_tactic&0x400==0 {return out,true}
 out.bl=u8(input.attribute)
 draw,valid:=r.bounded_traced(&out.random,table,5,input.precision,&out.draws,0x71137e)
 if !valid {return {},false}
 if i32(input.attribute)<=draw {return out,true}
 central:=input.x>=2 && input.x<=6
 if central && ((input.y>=10 && input.y<=11) || (input.y>=0 && input.y<=1)) {return out,true}
 if (input.side==1 && input.y>=6) || (input.side==0 && input.y<6) {return out,true}
 score:=transmute(i32)d_get32(input.frame,0x30)
 d_put32(&out.frame,0x14,4000-transmute(u32)score)
 d_put32(&out.frame,0x44,2000-transmute(u32)(score/2))
 out.adjusted=true
 return out,true
}
