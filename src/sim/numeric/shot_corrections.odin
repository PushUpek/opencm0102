package numeric

Shot_Angle_Values :: struct {narrow:bool,penalty:i16,bound:i32}
shot_angle_values :: proc(side:u8,x,y:i8,action:u8,attribute:u32,p:Precision)->(out:Shot_Angle_Values,ok:bool) {
 denominator:=abs(i32(4-x));if denominator==0 || side>1 {return {},false}
 numerator:=i32(y)+1;if side==0 {numerator=12-i32(y)}
 ratio,valid:=sb_div(sb_int(numerator),sb_int(denominator),p);if !valid {return {},false}
 squared:=sb_mul(ratio,ratio,p);out.narrow=sb_compare(squared,sb_f64(0x3fd3333333333333))<0
 penalty:=sb_sub(sb_int(740),sb_mul(squared,sb_int(2160),p),p)
 if sb_compare(penalty,sb_int(25))<0 {penalty=sb_int(25)}
 value:=sb_ftol(penalty);out.penalty=i16(value);if action==0x3a {out.penalty=i16(value)/3}
 attr,attr_ok:=sb_f32(attribute);if !attr_ok {return {},false};if sb_compare(attr,sb_int(1))<0 {attr=sb_int(1)}
 bound,bound_ok:=sb_div(sb_mul(sb_int(i32(out.penalty)),sb_int(5),p),attr,p);if !bound_ok {return {},false}
 out.bound=sb_ftol(bound);return out,true
}
Shot_Distance_Values :: struct {called:bool,site:u32,bound:i32,word_penalty:i16,bonus:i16}
shot_distance_values :: proc(distance:u32,action:u8,x,y:i8,trait:i8,field_b1,field_a1:u32,p:Precision)->(out:Shot_Distance_Values,ok:bool) {
 d,valid:=sb_f32(distance);if !valid {return {},false}
 one:=sb_int(1);post:=(y==0 || y==11) && abs(i32(x)-4)==1
 if (action==3 || action==0x39) && sb_compare(d,one)>=0 && !post {
  base:=sb_add(d,sb_int(2),p);value:=sb_power(base,8,p);value=sb_mul(value,sb_f64(0x3fd5555555555555),p)
  penalty:=min(15000,sb_ftol(value));if i16(penalty)<0 {penalty=15000}
  if action==0x3a {penalty=i32(i16(penalty))/8}
  out.called=true;out.site=0x701a28;out.bound=i32(i16(penalty));out.word_penalty=i16(out.bound/2);return out,true
 }
 if sb_compare(d,sb_int(0))==0 {out.bonus=200;return out,true}
 if sb_compare(d,one)==0 {out.bonus=100;return out,true}
 if sb_compare(d,sb_f64(0x3ff8000000000000))<=0 {return out,true}
 base:=sb_add(sb_mul(d,sb_f64(0x3fe3333333333333),p),sb_f64(0x3ff8000000000000),p)
 value:=min(30000,sb_ftol(sb_power(base,7,p)))
 divisor:=2;if action==0x3a {divisor=20}else if action==0x35 {divisor=15}
 reduced:=value/i32(divisor);out.word_penalty=i16(reduced/2)
 factor:Shot_Binary
 if action==0x35 {
  attr,attr_ok:=sb_f32(field_a1);if !attr_ok {return {},false}
  factor=sb_sub(one,sb_mul(attr,sb_f64(0x3fa999999999999a),p),p)
 }else{
  attr,attr_ok:=sb_f32(field_b1);if !attr_ok {return {},false}
  total:=sb_add(sb_int(i32(trait)),attr,p);factor=sb_sub(one,sb_mul(total,sb_f64(0x3f9999999999999a),p),p)
 }
 minimum:=sb_f64(0x3fc999999999999a);if sb_compare(factor,minimum)<0 {factor=minimum}
 out.called=true;out.site=0x701bae;out.bound=min(30000,sb_ftol(sb_mul(sb_int(reduced),factor,p)))
 return out,true
}
