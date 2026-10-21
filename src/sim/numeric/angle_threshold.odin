package numeric

// Exact signed f32 decoding on a 2^-64 scale. Bounded finite caller domain:
// magnitude zero, or 2^-32..32768; no host floating-point arithmetic.
angle_fixed :: proc(raw:u32)->(value:i128,ok:bool) {
 bits:=raw&0x7fffffff
 if bits==0 {return 0,true}
 if bits<0x2f800000 || bits>0x47000000 {return 0,false}
 exponent:=int(bits>>23)-86
 value=i128((bits&0x7fffff)|0x800000)<<uint(exponent)
 if raw>>31!=0 {value= -value}
 return value,true
}
angle_threshold :: proc(attribute:i8,box:bool,first,second,distance:u32,precision:Precision)->(value:i16,ok:bool) {
 a,va:=angle_fixed(first);b,vb:=angle_fixed(second);d,vd:=angle_fixed(distance)
 if !va || !vb || !vd {return 0,false}
 scale:=i128(1)<<64
 factor,constant:i128=5,40;if box {factor=4;constant=60}
 product:=round_dyadic(a*10,precision)
 total:=round_dyadic(product+i128(attribute)*factor*scale,precision)
 total=round_dyadic(total+constant*scale,precision)
 left:=i32(total/scale)
 right_value:=round_dyadic(d-b,precision)
 right_value=round_dyadic(right_value*20,precision)
 right_value=round_dyadic(right_value-50*scale,precision)
 right:=i32(right_value/scale)
 value=clamp(i16(u32(left)-u32(right)),i16(30),i16(135))
 return value,true
}
