package geometry
import n "../numeric"
Choice_Attribute_Gate_Result :: struct {called:bool,product,bound:i32,threshold_raw:i128,neighbor_called:bool}
// 006C723B..006C72C4. Raw threshold is in 2^-56 units. The RNG result
// overwrites local 64 before FILD; compare that draw, not the old product.
choice_attribute_gate :: proc(tactic:u16,a,b,c:i8,bound_score:i32,p:n.Precision)->(out:Choice_Attribute_Gate_Result,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if tactic==1 {return out,true}
 out.called=true;out.product=i32(a)*i32(b)*i32(c)*38
 out.bound=transmute(i32)(transmute(u32)bound_score*6)
 // Exact original double 0.1 = 7205759403792794 * 2^-56. FMUL rounds
 // at PC, then the double store rounds at 53 bits (including PC64).
 out.threshold_raw=n.round_dyadic(n.round_dyadic(i128(out.product)*7205759403792794,p),.Bits_53)
 return out,true
}

choice_attribute_gate_passes :: proc(gate:Choice_Attribute_Gate_Result,draw:i32)->bool {
 return gate.called && i128(draw)*(i128(1)<<56)<=gate.threshold_raw
}
