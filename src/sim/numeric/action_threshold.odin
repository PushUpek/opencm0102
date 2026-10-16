package numeric

// Original FMUL 18, FSUB subject+E5, FSUBR 90, then __ftol.
// Finite operands: zero or magnitude 2^-32..5000, nearest-even x87 PC.
action_threshold :: proc(argument,field:u32,precision:Precision)->(value:i32,ok:bool) {
 if precision!=.Bits_24 && precision!=.Bits_53 && precision!=.Bits_64 {return 0,false}
 a,va:=angle_fixed(argument);b,vb:=angle_fixed(field)
 if !va || !vb {return 0,false}
 scale:=i128(1)<<64
 v:=round_dyadic(a*18,precision)
 v=round_dyadic(v-b,precision)
 v=round_dyadic(90*scale-v,precision)
 return i32(v/scale),true
}
