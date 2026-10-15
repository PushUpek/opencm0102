package penalty

// Shared arithmetic of Decisions (0x006ECCF0..0x006ECD31) and Handling
// (0x006ECEF7..0x006ECF3E). The caller computes the earlier modifier.
// Partial numerical domain: finite modifier, |modifier|<=65536, multiples
// of 2^-16. No guessed names for the common int16 field at object+0x3B.
working_attribute :: proc(common:i16,skill:i8,modifier:f32,precision:Precision)->(value:f32,ok:bool) {
 if precision!=.Bits_24 && precision!=.Bits_53 && precision!=.Bits_64 {return 0,false}
 if !(modifier>=-65536 && modifier<=65536) {return 0,false}
 scaled:=f64(modifier)*65536
 if scaled!=f64(i64(scaled)) {return 0,false}
 n:=round_dyadic((i128(common)+2*i128(skill))*65536-i128(i64(scaled)),precision)
 // Binary64 0.1 = 3602879701896397 / 2^55, not exact decimal division.
 n=round_dyadic(n*3602879701896397,precision)
 stored:=round_dyadic(n,.Bits_24)
 value=f32(f64(stored)/2361183241434822606848.0) // denominator 2^71
 if n<0 {value=0}
 return value,true
}
