package numeric
Choice_Position_Values :: struct {product_raw,square_raw:i128,product_score,square_score,delta:i32}
// Zero or finite absolute 0.5..5000, exact on the 2^-24 grid.
choice_attribute_fixed24 :: proc(bits:u32)->(v:i128,ok:bool) {
 a:=bits&0x7fffffff;if a!=0 && (a<0x3f000000 || a>0x459c4000) {return 0,false}
 v=neighbor_distance_fixed24(a);if bits&0x80000000!=0 {v= -v};return v,true
}
// 006C712E..006C7174. Both ftol calls pop their argument; the second
// sequence squares the original +99 value left below the first calculation.
choice_position_values :: proc(field99,field_e5,field_c1:u32,p:Precision)->(out:Choice_Position_Values,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 a,va:=choice_attribute_fixed24(field99);b,vb:=choice_attribute_fixed24(field_e5);c,vc:=choice_attribute_fixed24(field_c1)
 if !va || !vb || !vc {return {},false}
 out.product_raw=round_dyadic(round_dyadic(b*c,p)*(-5),p)
 out.square_raw=round_dyadic(round_dyadic(a*a,p)*5,p)
 out.product_score=i32(out.product_raw/NEIGHBOR_SCALE);out.square_score=i32(out.square_raw/NEIGHBOR_SCALE)
 out.delta=out.square_score-out.product_score
 return out,true
}
