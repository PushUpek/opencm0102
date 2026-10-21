package numeric
Choice_Selector_Score :: struct {called:bool,branch:u8,raw:i128,bonus:i32}
// 006C771E..006C77FF. Raw is exact 2^-64 units; each original arithmetic
// instruction rounds separately at PC before the actual truncation boundary.
choice_selector_score :: proc(selector:i8,box:bool,distance_bits,goal_bits:u32,count:u8,field_ad,field9d,field99,field8d:u32,p:Precision)->(out:Choice_Selector_Score,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if selector!=52 && selector!=55 {return out,true}
 scale:=i128(1)<<64
 if box {
  d,vd:=angle_fixed(goal_bits);a,va:=angle_fixed(field_ad);if !vd || !va {return {},false}
  v:=round_dyadic(d*1000,p);v=round_dyadic(4000*scale-v,p)
  a=round_dyadic(a*100,p);out.raw=round_dyadic(v+a,p);out.branch=1
 }else{
  d,vd:=angle_fixed(distance_bits);if !vd {return {},false};if d>=3*scale || count>=3 {return out,true}
  a,va:=angle_fixed(field9d);b,vb:=angle_fixed(field99);c,vc:=angle_fixed(field8d);if !va || !vb || !vc {return {},false}
  a=round_dyadic(a*100,p);b=round_dyadic(b*50,p);v:=round_dyadic(a+b,p)
  c=round_dyadic(c*50,p);v=round_dyadic(v+c,p)
  constant:i128=3000;out.branch=2;if count!=0 {constant=2000;out.branch=3}
  out.raw=round_dyadic(v+constant*scale,p)
 }
 out.called=true;out.bonus=i32(out.raw/scale);return out,true
}
