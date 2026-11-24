package match
import n "../numeric"
import r "../random"

// Reached006F0CCF..006F0E2D, command15 and explicitly scoped17/18,
// both with the caller's fourth argument zero.
loop_carrier_score :: proc(s:^Match_State,table:[]i32,p:int,action:i16)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 if action!=15&&!((action==17&&read_u32(a,0xFF324)>=6||action==18&&read_u32(a,0xFF324)>=72)&&s.loop_carrier_scoped){return {ok=true,subject=p,boundary=0x006F0CCF}}
 energy,ok:=n.sb_f32(read_u32(a,p+0x4D));if !ok{return {subject=p}}
 missing:=10000-i32(i16(n.sb_ftol(energy)))
 square:=transmute(i32)(transmute(u32)missing*transmute(u32)missing)
 fatigue,valid:=r.bounded(&s.model.random,table,square/50000,pc);if !valid{return {subject=p}}
 if read_u32(a,0xFF324)>=156&&s.loop_carrier_args[4]!=0{
  field,f_ok:=n.sb_f32(read_u32(a,p+0x99));if !f_ok{return {subject=p}}
  boost:=n.sb_ftol(n.sb_add(field,n.sb_int(20),pc))
  put_u16(a,p+0x19C,u16(clamp(i16(read_u16(a,p+0x19C))+i16(boost),i16(-200),i16(200))))
 }
 bound:=i32(i16(read_u16(a,p+(action==15?0x138:(action==18?0x13E:0x13C)))))-i32(i16(fatigue))+i32(i16(read_u16(a,p+0x19C)))
 score,good:=r.bounded(&s.model.random,table,bound,pc);if !good{return {subject=p}}
 weather:=a[1];extra:=i32(0);weather_bound:=i32(0)
 switch weather {case 1,2:extra= -1;weather_bound=3;case 8:extra= -2;weather_bound=5;case 32:extra= -3;weather_bound=8}
 if weather_bound!=0{draw,draw_ok:=r.bounded(&s.model.random,table,weather_bound,pc);if !draw_ok{return {subject=p}};score+=extra-draw}
 phase:=i32(i8(a[0x8EA9]));noise,noise_ok:=r.bounded(&s.model.random,table,phase*phase*phase*50,pc);if !noise_ok{return {subject=p}}
 draw,draw_ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x29)))/10-30,pc);if !draw_ok{return {subject=p}}
 score=score-noise+draw
 s.loop_carrier_values={FIXTURE_BASE+u32(p),u32(u16(score)),u32(u16(action))}
 if s.loop_checkpoint==0x006F0E2D&&(read_u32(a,0xFF324)>=71?s.loop_notice_carrier_active:(read_u32(a,0xFF324)<6||s.loop_carrier_scoped)){return {ok=true,subject=p,boundary=0x006F0E2D}}
 return loop_carrier_selector(s,table,p)
}
