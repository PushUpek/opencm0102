package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006F7109..006F71E8, phase2/3. The goal-angle call has mode0 and
// NULL outputs: its literal angle comparison neither reads match-side nor draws.
loop_receive_mid :: proc(s:^Match_State,table:[]i32,p:int)->(command:u8,skill:i16,ok:bool){
 a:=s.fixture.arena[:];x,y:=i8(a[p+0x102]),i8(a[p+0x103]);side:=a[p+0x27]
 if side>1{return 0,0,false};end:=side==0?i8(11):i8(0)
 command=12;skill=i16(read_u16(a,p+0x132))
 aligned:=y==end&&x>=3&&x<=5
 if !aligned {
  index:=203+(4-int(x))*24+int(end)-int(y)
  if !s.angles_known||index<0||index>=407{return 0,0,false}
  aligned=g.angle_passes(i16(read_u16(a,p+0x19A)),s.model.angles[index],75)
 }
 distance,valid:=n.sb_f32(s.loop_arrival_values[1]);if !valid{return 0,0,false}
 if !aligned||n.sb_compare(distance,n.sb_f64(0x3FF68F5C28F5C28F))>=0{return command,skill,true}
 first,good:=r.bounded(&s.model.random,table,i32(skill),s.model.precision);if !good{return 0,0,false}
 alternative:=i16(read_u16(a,p+0x190));second,good_second:=r.bounded(&s.model.random,table,i32(alternative),s.model.precision);if !good_second{return 0,0,false}
 if second<=first{return command,skill,true}
 attr,attr_ok:=n.sb_f32(read_u32(a,p+0x99));if !attr_ok{return 0,0,false}
 third,good_third:=r.bounded(&s.model.random,table,n.sb_ftol(attr),s.model.precision);if !good_third{return 0,0,false}
 fourth,good_fourth:=r.bounded(&s.model.random,table,5,s.model.precision);if !good_fourth{return 0,0,false}
 if third>=fourth{command=59;skill=alternative}
 return command,skill,true
}
