package geometry
import n "../numeric"
import r "../random"
Action_Target_Final_Input :: struct {
 candidate:[446]u8,
 command:u8,match_state,match_intensity:i8,
 role:u16,carrier_present,carrier_self:bool,
 match_angle:i16,distance_bits:u32,
 random:r.State,precision:r.Precision,
}
Action_Target_Final_Result :: struct {
 score:i16,command,output1,output2:u8,
 random:r.State,draws:r.Draw_Trace,
}
final_word :: proc(p:[446]u8,off:int)->i32{return i32(i16(u16(p[off])|u16(p[off+1])<<8))}
// Full normal return paths of0070D690 for supported action bytes. Runtime
// distance-table word and tactical word are inputs. Diagnostic/fatal paths
// for unsupported commands or missing mandatory carrier remain outside domain.
action_target_final :: proc(i:Action_Target_Final_Input,table:[]i32)->(out:Action_Target_Final_Result,ok:bool){
 out.random=i.random;out.command=i.command
 if !r.valid(i.random,table,i.precision){return out,false}
 p:=i.candidate
 x,y:=i8(p[0x102]),i8(p[0x103]);side:=p[0x27]
 if side>1||x<0||x>8||y<0||y>11||i.match_angle<0||i.match_angle>359{return out,false}
 box:=x>=2&&x<=6&&((side==1&&y>=10)||(side==0&&y<=1))
 if i.command!=37&&i.command!=21&&!box {
  value,valid:=n.sb_f32(choice_u32(p,0x75));if !valid{return out,false}
  first,first_ok:=r.bounded_traced(&out.random,table,n.sb_ftol(n.sb_add(value,n.sb_int(2),n.Precision(i.precision))),i.precision,&out.draws,0x70d789);if !first_ok{return out,false}
  distance,distance_ok:=n.sb_f32(i.distance_bits);if !distance_ok{return out,false}
  second,second_ok:=r.bounded_traced(&out.random,table,n.sb_ftol(n.sb_add(distance,distance,n.Precision(i.precision))),i.precision,&out.draws,0x70d79c);if !second_ok{return out,false}
  if first<second {out.score= -20;return out,true}
 }
 if !i.carrier_present&&i.command!=21&&i.command!=37&&!action_post_special(i8(i.command)) {return out,false}
 penalty:i32;if i.carrier_self {penalty=final_word(p,0x19c)}
 condition,condition_ok:=n.sb_f32(choice_u32(p,0x4d));if !condition_ok{return out,false}
 delta:=i32(10000)-i32(i16(u16(n.sb_ftol(condition))))
 square:=i32(u32(delta)*u32(delta))
 fatigue,fatigue_ok:=r.bounded_traced(&out.random,table,square/50000,i.precision,&out.draws,0x70d89f);if !fatigue_ok{return out,false}
 angle_penalty:i32
 if !i.carrier_present {
  angle:=final_word(p,0x19a)-i32(i.match_angle);if angle<0 {angle= -angle};if i16(u16(angle))>180 {angle=360-angle}
  divisor:=5-i32(i.match_state);if divisor<1 {divisor=1}
  angle_bound:=i32(i16(u16(i32(i16(u16((180-angle)*2)))/i32(i16(u16(divisor))))))
  angle_penalty,ok=r.bounded_traced(&out.random,table,angle_bound,i.precision,&out.draws,0x70d909);if !ok{return out,false}
 }
 intensity:=i32(i8(u8(i.match_intensity)-1));intensity=intensity*intensity*intensity*20
 score:i32
 if i.role==1&&box {
  out.command=i.match_state==4?u8(1):u8(41)
  score=final_word(p,0x11a+int(out.command)*2)-fatigue-penalty
 }else {
  offset:=0
  switch out.command {
  case 12:offset=0x132
  case 21:offset=0x144
  case 19:offset=0x140
  case 33:offset=0x15c
  case 34:offset=0x15e
  case 37:offset=0x164
  case 42:offset=0x16e
  case 43:offset=0x170
  case 44:offset=0x172
  case 45:offset=0x174
  case 46:offset=0x176
  case 47:offset=0x178
  case 49:offset=0x17c
  case 50:offset=0x17e
  case 1,36,41:
  case:return out,false
  }
  if offset!=0 {score=final_word(p,offset)}
  switch out.command {
  case 12,21:score=score-i32(i16(u16(intensity)))-fatigue-angle_penalty-penalty
  case 19,33,34,42,43,44,45,46,47:score=score-fatigue-penalty
  case 37,49,50:score-=penalty
  }
  if (out.command==19||out.command==33||out.command==34)&&i16(u16(score))<2 {
   site:=out.command==19?u32(0x70da8b):(out.command==33?u32(0x70da48):u32(0x70da05))
   retry,retry_ok:=r.bounded_traced(&out.random,table,2,i.precision,&out.draws,site);if !retry_ok{return out,false}
   if retry!=0 {score=final_word(p,0x174)-fatigue-penalty;out.command=45}
  }
 }
 out.score=i16(u16(score))
 bound:i32;site:u32;add:u8;random_first:=false
 switch out.command {
 case 1:out.output1=1;bound=2;site=0x70db92;add=2
 case 41:out.output1=1;bound=2;site=0x70db63;add=2
 case 12:
 case 21:out.output1=1;out.output2=2
 case 19,33,45:out.output1=2;out.output2=2
 case 34:out.output2=2;random_first=true;bound=2;site=0x70dbef;add=1
 case 36,37:out.output2=2
 case 42:out.output2=2;random_first=true;bound=2;site=0x70dc8a
 case 43:out.output2=2
 case 44:out.output1=5;out.output2=2
 case 46:out.output2=2;random_first=true;bound=2;site=0x70dcdb
 case 47:out.output2=2;random_first=true;bound=4;site=0x70dd24;add=1
 case 49:random_first=true;bound=4;site=0x70dd24;add=1
 case 50:out.output2=2;random_first=true;bound=2;site=0x70dd24;add=1
 case:return out,false
 }
 if bound!=0 {value,valid:=r.bounded_traced(&out.random,table,bound,i.precision,&out.draws,site);if !valid{return out,false};if random_first {out.output1=u8(value)+add}else{out.output2=u8(value)+add}}
 return out,true
}
