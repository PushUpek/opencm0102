package geometry
import r "../random"
Action_Target_Flags_Input :: struct {candidate:[446]u8,cover,ahead,flag:u8,keeper_present:bool,keeper_y:i8,role:u16,random:r.State,precision:r.Precision}
Action_Target_Flags_Result :: struct {flag:u8,wide_calls,deep_calls:u32,random:r.State,draws:r.Draw_Trace}
// Complete006C949B..006C955D. Direct role table word, signed-byte geometry,
// conditional ordered RNG. Existing output byte is preserved unless set to1.
action_target_flags :: proc(i:Action_Target_Flags_Input,table:[]i32)->(out:Action_Target_Flags_Result,ok:bool){
 out.flag=i.flag;out.random=i.random;side:=i.candidate[0x27];if side>1||!r.valid(i.random,table,i.precision) {return out,false}
 if i.cover!=0 {out.flag=1;return out,true}
 y:=i8(i.candidate[0x103]);keeper:=i.keeper_present?i.keeper_y:(side==0?i8(12):i8(-1));guard:=side==0?y<=keeper:y>=keeper
 reached:=false
 if guard {value,valid:=r.bounded_traced(&out.random,table,10,i.precision,&out.draws,0x6c94fb);if !valid {return out,false};reached=value==0}
 if !reached {
  slot:=i8(i.candidate[0x19]);if slot<0||slot>10||i.role!=1 {return out,true}
  value,valid:=r.bounded_traced(&out.random,table,2,i.precision,&out.draws,0x6c9529);if !valid {return out,false};if value!=0 {return out,true}
 }
 if i.ahead!=0 {return out,true}
 out.wide_calls=1;x:=i8(i.candidate[0x102]);wide:=x<2||x>6
 if wide {out.deep_calls=1;if (side==0&&y<3)||(side==1&&y>8) {return out,true}}
 out.flag=1;return out,true
}
