package geometry
import n "../numeric"
import r "../random"
Choice_Neighbor_Input :: struct {state:Role_State,cells:[2][108]Neighbor_Cell,match_side,candidate:u8,gate:Choice_Attribute_Gate_Result,attribute104:i8,attribute105,attribute107:u8,incoming_x,incoming_y:u8,random:r.State,precision:n.Precision,distance_bits:u32,quality_score:i32}
Choice_Neighbor_Result :: struct {helper:Neighbor_Result,x,y:u8,moved:bool,distance_bits:u32,quality_score:i32,random:r.State}
// 006C72C4..006C740D. The applicable helper is composed with its real RNG.
choice_neighbor_step :: proc(input:Choice_Neighbor_Input,table:[]i32)->(out:Choice_Neighbor_Result,ok:bool) {
 if input.candidate>=40 || input.match_side>1 {return {},false}
 state:=input.state
 p:=state.players[input.candidate];if p.side<0 || p.side>1 || p.x<0 || p.x>8 || p.y<0 || p.y>11 {return {},false}
 out.x=u8(p.x);out.y=u8(p.y);out.distance_bits=input.distance_bits;out.quality_score=input.quality_score;out.random=input.random
 if !input.gate.neighbor_called {return out,true}
 helper,valid:=neighbor_choice_zero({state=input.state,cells=input.cells,subject_index=input.candidate,attribute_105=input.attribute105,attribute_107=input.attribute107,incoming_x=input.incoming_x,incoming_y=input.incoming_y,random=input.random,precision=input.precision},table);if !valid {return {},false}
 out.helper=helper;out.random=helper.random
 if !helper.accepted {return out,true}
 out.x=u8(clamp(int(i8(helper.x)),0,8));out.y=u8(clamp(int(i8(helper.y)),0,11))
 if out.x==u8(p.x) && out.y==u8(p.y) {return out,true}
 out.moved=true;nearest:f32=5000;other:=1-int(input.match_side)
 for i in other*20..<other*20+20 {
  q:=input.state.players[i];if q.slot<0 {continue}
  word:u16;if q.has_match>1 {return {},false};if q.has_match!=0 && q.slot<11 {if q.side<0 || q.side>1 {return {},false};word=role_word(&state,q,q.slot)}
  if word&1!=0 {continue}
  d,distance_ok:=pitch_distance(q.x,q.y,i8(out.x),i8(out.y));if !distance_ok {return {},false}
  if d==0 {nearest=0;break};if d<nearest {nearest=d}
 }
 out.distance_bits=transmute(u32)nearest
 word:u16;if p.has_match>1 {return {},false};if p.has_match!=0 && p.slot>=0 && p.slot<11 {word=role_word(&state,p,p.slot)}
 if word&0x40!=0 {
  delta:=i32(input.attribute104)*i32(i8(input.attribute105))*50
  out.quality_score=transmute(i32)(transmute(u32)out.quality_score+transmute(u32)delta)
 }
 return out,true
}
