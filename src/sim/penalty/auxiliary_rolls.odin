package penalty
import rng "../random"
Auxiliary_Rolls :: struct {values:[10]u8,bounds,draws:[14]i32}
// 006F44A0..006F45F1. All reads of +10E..+117 are signed byte reads;
// conversion of +4D*binary32(0.0025) retains only the signed low word before the first bound.
auxiliary_rolls :: proc(aux:Auxiliary_Bytes,field4d:f32,state:^rng.State,table:[]i32,p:Precision)->(r:Auxiliary_Rolls,ok:bool) {
 if !rng.valid(state^,table,rng.Precision(p)) || !rc_float_valid(field4d) {return {},false}
 first:=i32(rc_low_word(rf_mul(rf_32(field4d),rf_32(0.0025),p)))+i32(transmute(i8)aux[0])-25
 r.bounds={first,first,i32(transmute(i8)aux[2]),i32(transmute(i8)aux[2]),i32(transmute(i8)aux[3]),i32(transmute(i8)aux[4]),i32(transmute(i8)aux[5]),i32(transmute(i8)aux[6]),i32(transmute(i8)aux[6]),i32(transmute(i8)aux[1]),i32(transmute(i8)aux[1]),i32(transmute(i8)aux[7]),i32(transmute(i8)aux[8]),i32(transmute(i8)aux[9])}
 for bound,i in r.bounds {r.draws[i],ok=rng.bounded(state,table,bound,rng.Precision(p));if !ok {return {},false}}
 d:=r.draws
 results:=[10]i32{max(d[0],d[1]),d[11],max(d[9],d[10]),d[4],d[5],d[6],max(d[2],d[3]),max(d[7],d[8]),d[13],d[12]}
 for value,i in results {r.values[i]=u8(transmute(u32)value&255)}
 return r,true
}
