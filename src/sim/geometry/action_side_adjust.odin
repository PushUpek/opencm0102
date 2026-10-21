package geometry
import n "../numeric"

Action_Side_Adjust_Input :: struct {
 side:u8,
 has_record:[40]bool,
 record5d:[40]i8,
 field1a2:[40]u32,
 precision:n.Precision,
}
Action_Side_Adjust_Result :: struct {field1a2:[40]u32,calls:u32}
// Complete 006BB950(side, 0x40100000) -> 00716450, as called at 0070ED04.
// The helper compares the retained x87 product, after its first f32 store.
// Finite zero or absolute 2^-16..5000; caller supplies actual signed record+5D.
action_side_adjust :: proc(input:Action_Side_Adjust_Input)->(out:Action_Side_Adjust_Result,ok:bool) {
 if input.side>1 || input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 out.field1a2=input.field1a2
 for j in 0..<20 {
  i:=int(input.side)*20+j
  if !input.has_record[i] {continue}
  raw:=input.field1a2[i];bits:=raw&0x7fffffff
  if bits!=0 && (bits<0x37800000 || bits>0x459c4000) {return {},false}
  v:i128
  if bits!=0 {v=i128((bits&0x7fffff)|0x800000)<<uint(int(bits>>23)-108);v=v*9/4}
  if raw&0x80000000!=0 {v= -v}
  v=n.round_dyadic(v,input.precision)
  scale::i128(1)<<42
  minimum:=i128((25-i32(input.record5d[i]))*2)*scale
  negative_zero:=bits==0 && raw&0x80000000!=0
  if v<=minimum {v=minimum;negative_zero=false}
  if v>100*scale {v=100*scale;negative_zero=false}
  rounded:=n.round_dyadic(v,.Bits_24)
  out.field1a2[i]=transmute(u32)f32(f64(rounded)/f64(scale))
  if negative_zero {out.field1a2[i]=0x80000000}
  out.calls+=1
 }
 return out,true
}
