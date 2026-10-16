package geometry
import n "../numeric"
import r "../random"
Decision_Input :: struct {pressure:Pressure_Input,score:Score_Context_Input,match_flag:u8,cached:i32,frame:[768]u8,random:r.State}
Decision_Result :: struct {exit_id:u32,player_29:u16,cached_after:i32,bl:u8,pressure_called:bool,pressure_count:i8,pressure_sum:i16,frame:[768]u8,random:r.State,draws:r.Draw_Trace,list_count:u16,appended_count:u8,payloads:[2][446]u8}
d_get16 :: proc(frame:[768]u8,at:int)->u16 {return u16(frame[at])|u16(frame[at+1])<<8}
d_get32 :: proc(frame:[768]u8,at:int)->u32 {return u32(frame[at])|u32(frame[at+1])<<8|u32(frame[at+2])<<16|u32(frame[at+3])<<24}
d_put16 :: proc(frame:^[768]u8,at:int,value:u16) {frame[at]=u8(value);frame[at+1]=u8(value>>8)}
d_put32 :: proc(frame:^[768]u8,at:int,value:u32) {for k in 0..<4 {frame[at+k]=u8(value>>uint(k*8))}}

// 007110BB through exclusive exit 007111F9 or the mode-4 exit 00711339.
// Valid successful-allocation list model; original parent guards and the next
// instructions at either exit remain outside this boundary.
decision_step :: proc(input:Decision_Input,table:[]i32)->(out:Decision_Result,ok:bool) {
 p:=input.pressure
 if p.subject_index>=40 || input.cached< -1 || input.cached>=40 || !p.list_present || input.score.mode!=0 || !r.valid(input.random,table,p.precision) {return {},false}
 subject:=p.players[p.subject_index]
 if subject[0x27]>1 || p_u32(subject,0x19e)!=1 || input.score.side!=subject[0x27] {return {},false}
 if d_get16(input.frame,0x78)!=p.existing_count || d_get32(input.frame,0x7a)!=(p.existing_count>0?u32(1):u32(0)) || d_get32(input.frame,0x7e)!=u32(p.existing_count) {return {},false}
 out.frame=input.frame;out.cached_after=input.cached;out.bl=subject[0x27];out.player_29=p_u16(subject,0x29);out.random=input.random;out.list_count=p.existing_count
 score:=score_context(input.score)
 positions:=[5]int{0x4a,0x4b,0x6f,0x6d,0x6e}
 for value,i in score.values {out.frame[positions[i]]=value}
 if input.frame[0x2bc]==4 {out.exit_id=1;return out,true}
 if input.match_flag==255 {out.bl=input.frame[0x49];out.player_29=200;return out,true}
 pressure,valid:=pressure(p);if !valid {return {},false}
 out.pressure_called=true;out.pressure_count=pressure.count;out.pressure_sum=pressure.sum
 out.bl=u8(pressure.count);out.frame[0x49]=out.bl;d_put16(&out.frame,0x70,u16(pressure.sum))
 out.list_count=pressure.list_count;out.appended_count=pressure.appended_count;out.payloads=pressure.payloads
 d_put16(&out.frame,0x78,out.list_count);d_put32(&out.frame,0x7a,out.list_count>0?u32(1):u32(0));d_put32(&out.frame,0x7e,u32(out.list_count))
 if pressure.count==0 {
  bits,value,valid:=n.distance_decision(d_get32(out.frame,0x60),p.precision);if !valid {return {},false}
  d_put32(&out.frame,0x60,bits);out.player_29=u16(value)
 } else {
  sum:=i32(pressure.sum)
  if sum<0 {sum=0;d_put32(&out.frame,0x70,0)}
  product:=i32(u32(i32(pressure.count))*u32(sum)*u32(sum));d_put32(&out.frame,0x28,u32(product))
  value:= -n.truncated_three_quarters(product,p.precision)
  if value< -500 {
   draw,valid:=r.bounded_traced(&out.random,table,(value+500)/3,p.precision,&out.draws,0x7111a9);if !valid {return {},false}
   value=i32(u32(draw)-500)
  }
  value=clamp(value,-2000,32000);d_put32(&out.frame,0x58,u32(value))
  out.player_29=u16(n.truncated_three_quarters(value,p.precision))
 }
 return out,true
}
