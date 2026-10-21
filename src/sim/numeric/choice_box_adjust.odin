package numeric
Choice_Box_Values :: struct {mask:u8,square_raw,linear_raw:i128,square,linear:i32}
choice_box_values :: proc(source_box,target_box:bool,distance:u32,source106:i8,p:Precision)->(out:Choice_Box_Values,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if !target_box {return out,true}
 if distance!=0 && (distance<0x3f800000 || distance>0x459c4000) {return {},false}
 d:=neighbor_distance_fixed24(distance)
 if source_box {
  v:=round_dyadic(d*i128(source106),p);v=round_dyadic(v*d,p);v=round_dyadic(v*(-20000),p)
  out.mask|=1;out.square_raw=v<<16;out.square=i32(v/NEIGHBOR_SCALE)
 }
 v:=round_dyadic(d*i128(i32(source106)*32+200),p)
 out.mask|=2;out.linear_raw=v<<40;out.linear=i32(v/(i128(1)<<24))
 return out,true
}
