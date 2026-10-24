package geometry
import n "../numeric"
import r "../random"
Action_Target_Initialize_Input :: struct {
 x,y,phase:i8,source_present:bool,source_token:u32,source_side,fallback_side:u8,caches:[2]u32,precision:r.Precision,
}
Action_Target_Initialize_Result :: struct {early_return:bool,side:u8,distance:u32,bucket_offset:i32}
// Actual006C87E0..006C8924 before reading the signed cell count. No RNG.
// Includes source-null side fallback and the phase-1 cached-source return.
action_target_initialize :: proc(i:Action_Target_Initialize_Input)->(out:Action_Target_Initialize_Result,ok:bool){
 if i.precision!=.Bits_24&&i.precision!=.Bits_53&&i.precision!=.Bits_64{return out,false}
 side:=i.source_present?i.source_side:i.fallback_side;out.side=u8(side==0)
 if i.phase== -1&&(i.source_token==i.caches[0]||i.source_token==i.caches[1]){out.early_return=true;return out,true}
 dx:=i8(abs(i32(i.x)-4));dy:=i8(abs(i32(i.y)-(out.side==1?11:0)))
 raw:u32=0x447a0000
 if dx>=0&&dx<=8&&dy>=0&&dy<=11 {distances:=DISTANCE_BITS;raw=distances[int(dy)*9+int(dx)]}
 out.distance,ok=n.action_target_distance(raw,i.precision);if !ok{return out,false}
 out.bucket_offset=0x215e+(i32(i.x)*12+i32(i.y))*90
 return out,true
}
