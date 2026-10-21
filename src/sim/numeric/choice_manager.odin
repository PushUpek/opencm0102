package numeric

Choice_Manager_Value :: struct {raw:i128,score:i32}
// 006C70F7..006C710C: duplicate f32 F1, square at PC, multiply by -5 at
// PC, then truncate. Raw value is in 2^-80 units; finite f32 magnitude
// 2^-16..5000 (or zero), including fractional live-match attributes.
choice_manager_value :: proc(field_f1:u32,p:Precision)->(out:Choice_Manager_Value,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 bits:=field_f1&0x7fffffff
 if bits!=0 && (bits<0x37800000 || bits>0x459c4000) {return {},false}
 d:i128
 if bits!=0 {d=i128((bits&0x7fffff)|0x800000)<<uint(int(bits>>23)-110)}
 out.raw=round_dyadic(round_dyadic(d*d,p)*(-5),p)
 out.score=i32(out.raw/(i128(1)<<80))
 return out,true
}
