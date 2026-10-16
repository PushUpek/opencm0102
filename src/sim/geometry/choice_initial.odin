package geometry
import n "../numeric"

Choice_Initial_Input :: struct {state:Role_State,match_side:u8,candidate:u8,word35:i16,field4d:u32,precision:n.Precision}
Choice_Initial_Result :: struct {distance_bits:u32,tactic:u16,bound_score,quality_score:i32,numeric:n.Choice_Initial_Values}
// First candidate scores through 006C6EF0. The later goal/context/action
// adjustments remain caller work. No already-computed distance/score is supplied.
choice_initial :: proc(input:Choice_Initial_Input)->(out:Choice_Initial_Result,ok:bool) {
 if input.match_side>1 || input.candidate>=40 {return {},false}
 state:=input.state;c:=state.players[input.candidate]
 if c.slot<0 || c.side<0 || c.side>1 || c.x<0 || c.x>8 || c.y<0 || c.y>11 {return {},false}
 nearest:f32=5000
 other:=1-int(input.match_side)
 for i in other*20..<other*20+20 {
  p:=state.players[i];if p.slot<0 {continue}
  if p.has_match>1 {return {},false}
  word:u16
  if p.has_match!=0 && p.slot<11 {if p.side<0 || p.side>1 {return {},false};word=role_word(&state,p,p.slot)}
  if word&1!=0 {continue}
  d,valid:=pitch_distance(p.x,p.y,c.x,c.y);if !valid {return {},false}
  if d==0 {nearest=0;break}
  if d<nearest {nearest=d}
 }
 out.distance_bits=transmute(u32)nearest
 // Original candidate lookup is direct; it does not test candidate+19E.
 out.tactic=role_word(&state,c,c.slot)
 numeric,valid:=n.choice_initial_values(out.distance_bits,input.word35,input.field4d,out.tactic==1,input.precision);if !valid {return {},false}
 out.numeric=numeric;out.bound_score=numeric.distance_score;out.quality_score=numeric.quality_score
 if position_end(u8(c.side),c.y) {out.bound_score-=1500
 } else if position_half(u8(c.side),c.y) {
  if (input.match_side==0 && c.y<3) || (input.match_side==1 && c.y>8) {out.bound_score+=10000}else{out.bound_score+=3000}
 }
 return out,true
}
