package numeric

Choice_Initial_Values :: struct {
 distance_raw:i128, // exact 2^-48 units, before original __ftol
 quality_raw:i128, // exact 2^-64 units, before original __ftol
 distance_score,quality_score:i32,
 quality_called:bool,
}
// 006C6E47..006C6E5F and 006C6EB2..006C6ED6. Each arithmetic instruction
// rounds independently at x87 PC. Distance is zero or finite 1..5000;
// field4d is zero or finite magnitude 2^-32..32768, signed word35 is unrestricted.
choice_initial_values :: proc(distance_bits:u32,word35:i16,field4d:u32,tactic_one:bool,p:Precision)->(out:Choice_Initial_Values,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if distance_bits!=0 && (distance_bits<0x3f800000 || distance_bits>0x459c4000) {return {},false}
 d:=neighbor_distance_fixed24(distance_bits)
 v:=round_dyadic(d*d,p)
 v=round_dyadic(v*(-50),p)
 v=round_dyadic(5000*NEIGHBOR_SCALE-v,p)
 out.distance_raw=v;out.distance_score=i32(v/NEIGHBOR_SCALE)
 if tactic_one {return out,true}
 a,valid:=angle_fixed(field4d);if !valid {return {},false}
 scale:=i128(1)<<64
 q:=round_dyadic(a+i128(word35)*scale,p)
 q=round_dyadic(q-15000*scale,p)
 q=round_dyadic(q/4,p)
 out.quality_called=true;out.quality_raw=q;out.quality_score=i32(q/scale)
 return out,true
}
