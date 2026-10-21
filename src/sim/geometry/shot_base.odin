package geometry
import n "../numeric"

Shot_Base_Result :: struct {selection:Shot_Selection_Result,score:i16}
// Actual 00700BD0..00701711, with original early exits. Continues the independent
// action selection; subsequent geometry/weather/distance scoring is separate.
shot_base :: proc(input:Shot_Selection_Input,table:[]i32)->(out:Shot_Base_Result,ok:bool) {
 selection,valid:=shot_selection(input,table);if !valid {return {},false};out.selection=selection
 if selection.early {out.score=selection.score;return out,true}
 config:=input;s:=selection.keeper.players[input.subject];action:=selection.action
 skill_offset:=0x11a+int(i8(action))*2;if skill_offset<0 || skill_offset+2>len(s) {return {},false}
 quality,quality_ok:=n.shot_quality_short(choice_u32(s,0x4d));if !quality_ok {return {},false}
 difference:=10000-i32(quality);product:=transmute(i32)(transmute(u32)difference*transmute(u32)difference)
 bound:=product/50000
 common:i16=choice_i16(s,0x29);attribute:=choice_i16(s,0x19c);skill:=choice_i16(s,skill_offset);word39:i16;score:i16
 first_site:u32=0x70149f;if action==0x3a {first_site=0x7013d4}
 first,first_ok:=shot_draw(&selection,&config,table,bound,first_site);if !first_ok {return {},false}
 if action==0x3a {
  fifth:=i32(i16(first))/5
  penalty,penalty_ok:=shot_draw(&selection,&config,table,fifth,0x7013ef);if !penalty_ok {return {},false}
  boost,boost_ok:=shot_draw(&selection,&config,table,i32(attribute)/5,0x70141b);if !boost_ok {return {},false}
  word39=i16(i32(common)/2-penalty+210+boost)
  score=i16(i32(skill)+i32(attribute)/5-fifth+i32(common))
  a,a_ok:=shot_draw(&selection,&config,table,10,0x70145f);if !a_ok {return {},false};b,b_ok:=shot_draw(&selection,&config,table,10,0x701468);if !b_ok {return {},false};score+=i16(a-b)
 }else{
  if action!=0x35 {word39=i16(i32(common)/2+i32(attribute)-first)}
  penalty,penalty_ok:=shot_draw(&selection,&config,table,i32(i16(first)),0x7014e3);if !penalty_ok {return {},false}
  boost,boost_ok:=shot_draw(&selection,&config,table,i32(attribute),0x7014f2);if !boost_ok {return {},false}
  score=i16(i32(skill)-penalty+boost)
  state:=input.match_state
  if action==5 && (state==3 || state==4) {
   word39-=state==4?i16(300):i16(250)
   sites4:[3]u32={0x701544,0x701579,0x7015ae};sites3:[3]u32={0x701618,0x70164d,0x701682};fields:[3]int={0x79,0x81,0xe5}
   for at,j in fields {
    raw:=choice_u32(s,at);value,value_ok:=n.angle_fixed(raw);if !value_ok {return {},false}
    if value<15*(i128(1)<<64) {
     b,b_ok:=n.shot_attribute_bound(raw,input.precision);if !b_ok {return {},false};site:=sites3[j];if state==4 {site=sites4[j]}
     draw,draw_ok:=shot_draw(&selection,&config,table,b,site);if !draw_ok {return {},false};score+=i16(draw)
    }
   }
   if state==4 {score+=i16(-400+i32(i8(s[0x109]))*30)}else{score+=i16((i32(i8(s[0x109]))-15)*20)}
  }else if action==0x39 || state==3 {
   b:i32=400;if action==0x39 {var_ok:bool;b,var_ok=n.shot_special_bound(choice_u32(s,0x79),state,input.precision);if !var_ok {return {},false}}
   draw,draw_ok:=shot_draw(&selection,&config,table,b,0x7016e9);if !draw_ok {return {},false};score-=i16(draw);word39-=i16(draw)
  }
  a,a_ok:=shot_draw(&selection,&config,table,i32(common),0x7016fc);if !a_ok {return {},false}
  b,b_ok:=shot_draw(&selection,&config,table,i32(score),0x701707);if !b_ok {return {},false};score=i16(a+b)
 }
 selection.keeper.players[input.subject][0x39]=u8(word39);selection.keeper.players[input.subject][0x3a]=u8(u16(word39)>>8)
 out.selection=selection;out.score=score;return out,true
}
