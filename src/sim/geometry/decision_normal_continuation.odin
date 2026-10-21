package geometry
import n "../numeric"

Decision_Normal_Input :: struct {source:[446]u8,frame:[768]u8,tactics:[2][11]u16,precision:n.Precision}
Decision_Normal_Result :: struct {frame:[768]u8,ratio_adjusted,role_called,numeric_called,half_adjusted:bool,role:u16,numeric_raw:i128,numeric_value:i32}
// Complete normal continuation 00711A87..00711B1A, no RNG or player writes.
// +18 comparison includes infinities and unordered (including signaling NaN
// under masked x87). Reached +9D: zero or finite abs 2^-16..5000.
decision_normal_continuation :: proc(input:Decision_Normal_Input)->(out:Decision_Normal_Result,ok:bool) {
 if input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 out.frame=input.frame
 bits:=d_get32(input.frame,0x18);magnitude:=bits&0x7fffffff
 unordered:=magnitude>0x7f800000
 below:=unordered || bits&0x80000000!=0 || magnitude<0x40400000
 value:=transmute(i32)d_get32(out.frame,0x10)
 if below && value>0 {out.ratio_adjusted=true;d_put32(&out.frame,0x44,d_get32(out.frame,0x44)-u32(value/5))}
 if choice_u32(input.source,0x19e)==0 {return out,true}
 out.role_called=true;slot:=i8(input.source[0x19])
 if slot<0 || slot>10 {return out,true}
 side:=input.source[0x27];if side>1 {return {},false}
 out.role=input.tactics[side][slot]
 if out.role!=1 {return out,true}
 if input.source[0x10a]!=0 {
  raw:=choice_u32(input.source,0x9d);a:=raw&0x7fffffff
  if a!=0 && (a<0x37800000 || a>0x459c4000) {return {},false}
  v:i128;if a!=0 {v=i128((a&0x7fffff)|0x800000)<<uint(int(a>>23)-110)}
  if raw&0x80000000!=0 {v= -v}
  scale::i128(1)<<40
  out.numeric_called=true;out.numeric_raw=n.round_dyadic(n.round_dyadic(v*250,input.precision)-5000*scale,input.precision)
  out.numeric_value=i32(out.numeric_raw/scale)
  d_put32(&out.frame,0x14,d_get32(out.frame,0x14)+transmute(u32)out.numeric_value)
 }
 y:=i8(input.source[0x103])
 if (side==0 && y<6) || (side==1 && y>=6) {out.half_adjusted=true;d_put32(&out.frame,0x10,d_get32(out.frame,0x10)-25000)}
 return out,true
}
