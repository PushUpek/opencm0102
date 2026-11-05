package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006F6C00 prefix on the measured high-angle reception path.
loop_receive :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 s.loop_receive_mid_seen=false;s.loop_receive_clear_seen=false
 a:=s.fixture.arena[:];pc:=s.model.precision;args:=s.loop_arrival_args;side:=a[p+0x27];if side>1{return {subject=p}}
 distance,valid:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),4,side==0?i8(11):i8(0));if !valid{return {subject=p}}
 phase:=i8(a[0x8EA9]);quality:=i16(args[0])
 if i8(args[1])== -1{s.loop_arrival_args[1]=u32(a[0x8EA7]);s.loop_arrival_args[2]=u32(a[0x8EA8])}
 energy,ok:=n.sb_f32(read_u32(a,p+0x4D));if !ok{return {subject=p}}
 missing:=i32(10000)-i32(i16(n.sb_ftol(energy)));square:=transmute(i32)(transmute(u32)missing*transmute(u32)missing)
 noise,noise_ok:=r.bounded(&s.model.random,table,square/50000,pc);if !noise_ok{return {subject=p}}
 delta:=i16(abs(i32(i16(read_u16(a,p+0x19A)))-i32(i16(read_u16(a,0x8ED8)))))
 if delta>180{delta=360-delta}
 denominator:=max(1,5-i32(phase));angle:=i32(i16((180-i32(delta))*2))/i32(i16(denominator))
 if delta<90{angle*=11-i32(delta)/10}else{angle*=2}
 extra:=i16(i8(u8(a[0x8EAA]-1)))
 quality=i16(u16(quality)-u16(i32(extra)*i32(extra)*i32(extra)*20))
 if extra!=0 {
  penalty:=i32(0)
  if a[1]==2{draw,good:=r.bounded(&s.model.random,table,3,pc);if !good{return {subject=p}};penalty=draw+1
  }else if a[1]==32{draw,good:=r.bounded(&s.model.random,table,8,pc);if !good{return {subject=p}};penalty=draw+3}
  quality=i16(u16(quality)-u16(penalty*i32(extra)))
 }
 s.loop_arrival_previous=read_u32(a,0xF57A)
 s.loop_arrival_args[0]=u32(u16(quality))
 s.loop_arrival_values={transmute(u32)noise,transmute(u32)distance,u32(u16(delta)),transmute(u32)angle,u32(u16(quality)),u32(u8(phase)),0,0}
 if delta<=90{
  if loop_receive_checkpoint(s,0x006F6DAC){return {ok=true,subject=p,boundary=0x006F6DAC}}
  low:=loop_receive_low(s,table,p);if !low.ok||low.boundary!=0{return low}
 }
 if loop_receive_checkpoint(s,0x006F6E96){return {ok=true,subject=p,boundary=0x006F6E96}}
 return loop_receive_choice(s,table,p)
}
