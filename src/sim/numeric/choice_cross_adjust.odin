package numeric
Choice_Cross_Values :: struct {mask:u8,first_raw,second_raw,bonus_raw:i128,first,second,bonus:i32}
choice_cross_values :: proc(cross,boost:bool,source106:i8,candidate_ad,source8d,source_e1:u32,p:Precision)->(out:Choice_Cross_Values,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if !cross {return out,true}
 ad,va:=angle_fixed(candidate_ad);s,vs:=angle_fixed(source8d);if !va || !vs {return {},false}
 scale:=i128(1)<<64;a:=i128(source106)
 b:=round_dyadic(ad*100,p);c:=round_dyadic(s*100,p)
 v:=round_dyadic(b+500*scale,p);v=round_dyadic(v*a,p);v=round_dyadic((v*13421773)/(i128(1)<<27),p)
 out.first_raw=round_dyadic(v+c,p);out.first=i32(out.first_raw/scale)
 v=round_dyadic(3000*scale-b,p);v=round_dyadic(v*a,p);v=round_dyadic((v*13421773)/(i128(1)<<27),p)
 out.second_raw=round_dyadic(v+c,p);out.second=i32(out.second_raw/scale);out.mask=3
 if boost {
  e,valid:=angle_fixed(source_e1);if !valid {return {},false}
  out.bonus_raw=round_dyadic(round_dyadic(e*100,p)+500*scale,p);out.bonus=i32(out.bonus_raw/scale);out.mask|=4
  out.first=transmute(i32)(transmute(u32)out.first+transmute(u32)out.bonus);out.second=transmute(i32)(transmute(u32)out.second+transmute(u32)out.bonus)
 }
 return out,true
}
