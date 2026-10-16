package numeric

// Original FMUL 0.75 at x87 PC then __ftol. FILD's i32 input is exact.
truncated_three_quarters :: proc(value:i32,precision:Precision)->i32 {
 return i32(round_dyadic(i128(value)*3,precision)/4)
}

// Positive finite distance domain from the preceding spatial span (plus -0).
// Returns the optionally clamped local bits and trunc(distance*60 + 57), with
// two distinct x87 precision rounds. The fixed 2^-64 scale is exact here.
distance_decision :: proc(raw:u32,precision:Precision)->(bits:u32,result:i32,ok:bool) {
 bits=raw
 if raw==0 || raw==0x80000000 {return bits,57,true}
 if raw<0x2f800000 || raw>0x459c4000 {return 0,0,false}
 if raw>0x40600000 {bits=0x40600000}
 mantissa:=i128((bits&0x7fffff)|0x800000)
 exponent:=int((bits>>23)&255)-86
 scaled:=mantissa<<uint(exponent)
 product:=round_dyadic(scaled*60,precision)
 total:=round_dyadic(product+(i128(57)<<64),precision)
 return bits,i32(total/(i128(1)<<64)),true
}
