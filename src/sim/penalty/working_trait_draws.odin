package penalty
import rng "../random"

Working_Trait_Input :: struct {
 active:bool,
 flags:u32,
 staff5a,staff5b,staff5d:i8,
 has_other:bool,
 other0d:i16,
}
Working_Trait_Result :: struct {
 values:[34]f32,
 draw_count,fast_count:u8,
 draw_bounds,draw_values:[2]i32,
}
// 006EE503..006EE72D. Flag20000 precedes flag40; fallback bounds are20 and25.
working_trait_draws :: proc(values:[34]f32,x:Working_Trait_Input,state:^rng.State,table:[]i32,p:Precision,phase:int=2)->(r:Working_Trait_Result,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if phase<1 || phase>2 || !wa_values_valid(values) {return {},false}
 r.values=values
 if !x.active {return r,true}
 mask:u32=0x20000;if phase==2 {mask|=0x40}
 eligible:=x.staff5a<5 && x.staff5b<6 && x.staff5d<10
 // The original dereferences staff61 on this path before comparing other0D.
 if x.flags&mask!=0 && eligible && !x.has_other {return {},false}
 fast:=eligible && x.has_other && x.other0d>5250
 for i in 0..<phase {
  flag:u32=0x20000;bound:i32=20
  if i==1 {flag=0x40;bound=25}
  if x.flags&flag==0 {continue}
  if fast {
   r.fast_count+=1
   for offset in ([2]int{0xf5,0x91}) {wa_scale(&r.values,offset,0x3f4ccccd,p)}
   for offset in ([4]int{0x9d,0xf1,0x95,0xc1}) {wa_scale(&r.values,offset,0x3f666666,p)}
  } else {
   if state==nil {return {},false}
   draw,valid:=rng.bounded(state,table,bound,rng.Precision(p));if !valid {return {},false}
   j:=int(r.draw_count);r.draw_bounds[j]=bound;r.draw_values[j]=draw;r.draw_count+=1
   if int(x.staff5a)<int(draw) {
    for offset in ([3]int{0xf5,0x91,0xc1}) {wa_scale(&r.values,offset,0x3f733333,p)}
    for offset in ([3]int{0x9d,0xf1,0x95}) {wa_scale(&r.values,offset,0x3f666666,p)}
   }
  }
 }
 return r,true
}
