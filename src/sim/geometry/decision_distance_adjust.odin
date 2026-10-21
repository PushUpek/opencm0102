package geometry
import n "../numeric"
import r "../random"

Decision_Distance_Input :: struct {source,cached:[446]u8,has_cached:bool,state:i8,opponent_count:i8,frame:[768]u8,bl:u8,random:r.State,precision:r.Precision}
Decision_Distance_Result :: struct {frame:[768]u8,bl:u8,random:r.State,draws:r.Draw_Trace,power_called,overlap_adjusted:bool}
d_distance_draw :: proc(out:^Decision_Distance_Result,precision:r.Precision,table:[]i32,bound:i32,site:u32)->(i32,bool){return r.bounded_traced(&out.random,table,bound,precision,&out.draws,site)}
// Closed 00711761..007118EA, valid pitch coordinates, finite attribute/distance
// domain. Power exports an exact double cube only for integer bases 0..32;
// this is independently verified against CRT, not a generic pow approximation.
decision_distance_adjust :: proc(input:Decision_Distance_Input,table:[]i32)->(out:Decision_Distance_Result,ok:bool) {
 if !r.valid(input.random,table,input.precision) {return {},false}
 out.frame=input.frame;out.bl=input.bl;out.random=input.random
 if input.state>=4 {return out,true}
 distance,valid:=n.sb_f32(d_get32(input.frame,0x18));if !valid {return {},false}
 if n.sb_compare(distance,n.sb_int(0))<=0 {return out,true}
 p:=input.precision;s:=input.source
 if input.frame[0x68]==2 {
  cube,cube_ok:=n.decision_distance_cube(d_get32(input.frame,0x18),p);if !cube_ok {return {},false}
  out.power_called=true
  d_put32(&out.frame,0x9c,u32(cube));d_put32(&out.frame,0xa0,u32(cube>>32));d_put32(&out.frame,0x28,choice_u32(s,0x95))
  draw,draw_ok:=d_distance_draw(&out,p,table,4,0x7117bf);if !draw_ok {return {},false}
  attr,attr_ok:=n.sb_f32(choice_u32(s,0x95));if !attr_ok {return {},false}
  value:=n.sb_mul(n.sb_add(n.sb_mul(attr,attr,p),n.sb_int(1),p),n.sb_f64(0x3fe0000000000000),p)
  narrow:=i32(i16(n.sb_ftol(value)));d_put32(&out.frame,0x20,transmute(u32)narrow)
  value=n.sb_mul(n.sb_mul(n.sb_int(narrow),n.sb_int(draw+1),p),n.sb_f64(cube),p)
  low,low_ok:=n.decision_trunc_low32(value);if !low_ok {return {},false}
  d_put32(&out.frame,0x14,d_get32(out.frame,0x14)+low)
 }
 if !input.has_cached {return {},false}
 x:=i8(s[0x102]);y:=i8(s[0x103]);cx:=i8(input.cached[0x102]);cy:=i8(input.cached[0x103]);side:=s[0x27]
 if side>1 {return {},false}
 d,d_ok:=pitch_distance(x,y,cx,cy);if !d_ok {return {},false}
 out.bl=u8(y)
 if d!=0 {return out,true}
 out.bl=u8(i32(x)*12+i32(y))
 if input.opponent_count!=1 {return out,true}
 a99,ok99:=n.sb_f32(choice_u32(s,0x99));a95,ok95:=n.sb_f32(choice_u32(s,0x95));if !ok99 || !ok95 {return {},false}
 first,first_ok:=d_distance_draw(&out,p,table,n.sb_ftol(n.sb_mul(a99,n.sb_int(10),p)),0x711896);if !first_ok {return {},false}
 second,second_ok:=d_distance_draw(&out,p,table,n.sb_ftol(n.sb_mul(a95,n.sb_int(10),p)),0x7118af);if !second_ok {return {},false}
 delta:=transmute(i32)(transmute(u32)second-transmute(u32)first);d_put32(&out.frame,0x20,transmute(u32)delta)
 value:=n.sb_mul(n.sb_add(n.sb_mul(distance,n.sb_int(50),p),n.sb_int(150),p),n.sb_int(delta),p)
 low,low_ok:=n.decision_trunc_low32(value);if !low_ok {return {},false}
 d_put32(&out.frame,0x4c,1);d_put32(&out.frame,0x14,d_get32(out.frame,0x14)+low);out.overlap_adjusted=true
 return out,true
}
Decision_Distance_Step_Input :: struct {previous:Decision_Score_Margin_Step_Input}
Decision_Distance_Step_Result :: struct {previous:Decision_Score_Margin_Step_Result,distance:Decision_Distance_Result}
decision_distance_step :: proc(input:Decision_Distance_Step_Input,table:[]i32)->(out:Decision_Distance_Step_Result,ok:bool){
 previous,valid:=decision_score_margin_step(input.previous,table);if !valid {return {},false}
 config:=input.previous.previous.previous.choice;source:=previous.players[config.subject];side:=source[0x27];if side>1 {return {},false}
 cached_index:=input.previous.previous.previous.decision.cached;cached:[446]u8;if cached_index>=40 || cached_index< -1 {return {},false};if cached_index>=0 {cached=previous.players[cached_index]}
 x:=i8(source[0x102]);y:=i8(source[0x103]);if x<0 || x>8 || y<0 || y>11 {return {},false}
 result,result_ok:=decision_distance_adjust({source=source,cached=cached,has_cached=cached_index>=0,state=config.state,opponent_count=config.cells[1-int(side)][int(x)*12+int(y)].count,frame=previous.margin.frame,bl=previous.previous.action.bl,random=previous.margin.random,precision=config.precision},table)
 if !result_ok {return {},false};return {previous,result},true
}
