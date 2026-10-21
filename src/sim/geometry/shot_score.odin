package geometry
import n "../numeric"

Shot_Score_Input :: struct {selection:Shot_Selection_Input,weather,pitch:i8}
Shot_Score_Result :: struct {selection:Shot_Selection_Result,score:i16,narrow,far:bool}
// Independent complete shot helper, with bounded finite raw binary operands.
shot_score :: proc(input:Shot_Score_Input,table:[]i32)->(out:Shot_Score_Result,ok:bool) {
 base,valid:=shot_base(input.selection,table);if !valid {return {},false}
 selection:=base.selection;score:=base.score
 if selection.early {return {selection=selection,score=score},true}
 config:=input.selection;source:=selection.keeper.players[config.subject];x:=i8(source[0x102]);y:=i8(source[0x103]);side:=source[0x27];action:=selection.action;word:=choice_i16(source,0x39)
 if x<3 || x>5 {
  angle,angle_ok:=n.shot_angle_values(side,x,y,action,choice_u32(source,0xe5),config.precision);if !angle_ok {return {},false}
  out.narrow=angle.narrow
  draw,draw_ok:=shot_draw(&selection,&config,table,angle.bound,0x701826);if !draw_ok {return {},false}
  score-=i16(draw);word-=angle.penalty/2
 }
 distance:=transmute(f32)selection.distance_bits;out.far=f64(distance)>2.2 && !position_box_target(u8(side==0),x,y)
 if out.far {
  switch action {
  case 0x17,0x1a,0x1b,0x1d:
   first_bound,second_bound:i32;first_site,second_site:u32
   switch input.weather {case 2:first_bound=5;second_bound=2;first_site=0x701945;second_site=0x70194e
    case 3:first_bound=10;second_bound=5;first_site=0x70192c;second_site=0x701935
    case 4:first_bound=15;second_bound=10;first_site=0x701913;second_site=0x70191c}
   if first_site!=0 {
    a,a_ok:=shot_draw(&selection,&config,table,first_bound,first_site);if !a_ok {return {},false};b,b_ok:=shot_draw(&selection,&config,table,second_bound,second_site);if !b_ok {return {},false};score+=i16(b-a)
   }
  case 0x16:
   if input.pitch==2 {draw,draw_ok:=shot_draw(&selection,&config,table,4,0x7018f3);if !draw_ok {return {},false};score+=i16(draw)
   }else if input.pitch==32 {a,a_ok:=shot_draw(&selection,&config,table,5,0x7018da);if !a_ok {return {},false};b,b_ok:=shot_draw(&selection,&config,table,5,0x7018e3);if !b_ok {return {},false};score+=i16(a-b)}
  }
 }
 keeper:=selection.keeper.players[selection.keeper.selected-1]
 if !shot_keeper_role(keeper,config.tactics) {draw,draw_ok:=shot_draw(&selection,&config,table,500,0x70197f);if !draw_ok {return {},false};score+=i16(draw);word+=250}
 values,values_ok:=n.shot_distance_values(selection.distance_bits,action,x,y,i8(source[0x109]),choice_u32(source,0xb1),choice_u32(source,0xa1),config.precision);if !values_ok {return {},false}
 if values.called {draw,draw_ok:=shot_draw(&selection,&config,table,values.bound,values.site);if !draw_ok {return {},false};score-=i16(draw)}
 score+=values.bonus;word+=values.bonus-values.word_penalty
 message:u16=0x1f81
 switch action {
 case 3:message=out.narrow?u16(0x1fb8):(out.far?u16(0x1faa):u16(0x1f92))
 case 5:message=out.narrow?u16(0x1fb7):(out.far?u16(0x1fa9):u16(0x1f91))
 case 0x16:message=out.narrow?u16(0x1fb0):(out.far?u16(0x1fa2):u16(0x1f86))
 case 0x17:message=out.narrow?u16(0x1fbb):(out.far?u16(0x1fad):u16(0x1f99))
 case 0x18:message=out.narrow?u16(0x1fb9):(out.far?u16(0x1fab):u16(0x1f93))
 case 0x19:message=out.narrow?u16(0x1fba):(out.far?u16(0x1fac):u16(0x1f96))
 case 0x1a:message=out.narrow?u16(0x1fb1):(out.far?u16(0x1fa3):u16(0x1f89))
 case 0x1b:message=out.narrow?u16(0x1fb3):(out.far?u16(0x1fa5):u16(0x1f8b))
 case 0x1c:message=out.narrow?u16(0x1fb5):(out.far?u16(0x1fa7):u16(0x1f8d))
 case 0x1d:message=out.narrow?u16(0x1fb6):(out.far?u16(0x1fa8):u16(0x1f8e))
 case 0x39:message=out.narrow?u16(0x1fbc):(out.far?u16(0x1fae):u16(0x1f9c))
 case 0x3a:message=0x1f9d
 case 0x35:
  if out.narrow {message=0x1fbd}else if out.far {message=0x1faf}else{draw,draw_ok:=shot_draw(&selection,&config,table,3,0x701f72);if !draw_ok {return {},false};message=draw!=0?u16(0x1fbe):u16(0x21bd)}
 }
 selection.message=message;selection.keeper.players[config.subject][0x39]=u8(word);selection.keeper.players[config.subject][0x3a]=u8(u16(word)>>8)
 out.selection=selection;out.score=score;return out,true
}
