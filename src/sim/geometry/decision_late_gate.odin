package geometry
import r "../random"
import rec "../records"

Decision_Late_Input :: struct {
 source:[446]u8,
 state:i8,
 clock:i16,
 record5c:i8,
 frame:[768]u8,
 ebx:u32,
 eligibility:rec.Decision_Eligibility_Input,
 score:Score_Context_Input,
 random:r.State,
 precision:r.Precision,
}
Decision_Late_Result :: struct {
 frame:[768]u8,
 ebx:u32,
 random:r.State,
 draws:r.Draw_Trace,
 exit_address:u32,
 stack_delta:i32,
 pushed_argument:u32,
 fixture_called,context_called,adjusted:bool,
}
// 007118EA..00711A87; the early result stops BEFORE 007139CB/0070EC80.
// Full callee-saved EBX is preserved or replaced by first RNG+70.
decision_late_gate :: proc(input:Decision_Late_Input,table:[]i32)->(out:Decision_Late_Result,ok:bool) {
 if !r.valid(input.random,table,input.precision) {return {},false}
 out.frame=input.frame;out.ebx=input.ebx;out.random=input.random;out.exit_address=0x711a87
 if input.frame[0x68]!=0 || i32(d_get32(input.frame,0x30))>=3000 || input.frame[0x2bc]==4 {return out,true}
 if choice_u32(input.source,0x19e)==0 {return {},false}
 first,first_ok:=r.bounded_traced(&out.random,table,20,input.precision,&out.draws,0x711921);if !first_ok {return {},false}
 out.ebx=transmute(u32)first+70
 if i32(input.clock)/11<=i32(out.ebx) {return out,true}
 s:=input.source;side:=s[0x27];x:=i8(s[0x102]);y:=i8(s[0x103])
 if side>1 || x<0 || x>8 || y<0 || y>11 {return {},false}
 if position_box_target(u8(side==0),x,y) || s[0x106]==0 || input.state>=3 {return out,true}
 a,a_ok:=r.bounded_traced(&out.random,table,i32(input.record5c),input.precision,&out.draws,0x7119b5);if !a_ok {return {},false}
 b,b_ok:=r.bounded_traced(&out.random,table,10,input.precision,&out.draws,0x7119be);if !b_ok {return {},false}
 if a>=b {return out,true}
 if input.eligibility.side!=side {return {},false}
 out.fixture_called=true
 allowed,allowed_ok:=rec.decision_fixture_gate(input.eligibility);if !allowed_ok {return {},false};if !allowed {return out,true}
 if input.score.side!=side || input.score.mode!=1 {return {},false}
 out.context_called=true;score:=score_context(input.score)
 positions:=[5]int{0x4a,0x4b,0x6f,0x6d,0x6e}
 for value,i in score.values {out.frame[positions[i]]=value}
 value:=i8(score.returned);if value<=0 || value>=3 {return out,true}
 if position_wide(x) && position_end(side,y) {out.exit_address=0x7139cb;out.stack_delta= -4;out.pushed_argument=1;return out,true}
 if !((side==1 && y<6) || (side==0 && y>=6)) || choice_i16(s,0x29)<= -20 || i32(d_get32(input.frame,0x10))>=0 {return out,true}
 out.frame[0x5f]=1;d_put32(&out.frame,0x14,d_get32(input.frame,0x14)+4000);out.adjusted=true
 return out,true
}
