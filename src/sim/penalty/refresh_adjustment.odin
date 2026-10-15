package penalty

// 0x006EC3F0..0x006EC4CC; input flags are CMP AX,10 and AX=object+0x33.
// Staff fields remain offset-named; their gameplay labels are unverified.
refresh_adjustment :: proc(field_33,field_31:i16,staff_58,staff_5a,staff_5b:i8,
 has_match:bool,first_mask:u16)->i8 {
 strongest:=max(int(staff_58),int(staff_5a))
 a:int
 if field_33>10 {a=int(field_33)/4}
 else {a=((10-int(field_33))*(strongest-10))/10}
 b:int
 if field_31<0 {b=(-(strongest-10)*int(field_31))/10}
 else {b=min(((int(staff_5b)-10)*int(field_31))/10,10)}
 // ADD BL,DL wraps before the signed comparisons/clamp.
 wrapped:=transmute(i8)u8((a+b)&255)
 if has_match && first_mask==1 {return clamp(wrapped,i8(-5),i8(15))}
 return clamp(wrapped,i8(-10),i8(10))
}
