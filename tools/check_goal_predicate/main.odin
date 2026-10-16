package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+98304*265 || u32le(raw)!=0x314c4f47 || u32le(raw[4:])!=98304 || u32le(raw[8:])!=265 {os.exit(2)};defer delete(raw)
 for k in 0..<98304 {
  b:=raw[12+k*265:];input:g.Goal_Input
  for &p,i in input.state.players {at:=i*5;p.slot=i8(b[at]);p.side=i8(b[at+1]);p.x=i8(b[at+2]);p.y=i8(b[at+3]);p.has_match=b[at+4]}
  for side in 0..<2 {for &v,i in input.state.tactics[side] {v=u16le(b[200+(side*11+i)*2:])}}
  input.subject_index=b[244];input.blocked_count=i8(b[245]);input.current_angle=i16(u16le(b[246:]));input.target_angle=i16(u16le(b[248:]));input.precision=n.Precision(u32le(b[250:]));subject:=input.state.players[input.subject_index]
  distance,distance_ok:=g.goal_distance_bits(u8(subject.side),subject.x,subject.y);facing,facing_ok:=g.goal_facing(u8(subject.side),subject.x,subject.y,input.current_angle,input.target_angle);out,ok:=g.goal_predicate(input)
  if !ok || !distance_ok || !facing_ok || distance!=u32le(b[254:]) || u8(facing)!=b[258] || out.value!=b[259] || u8(out.threshold_called)!=b[260] || out.threshold_bits!=u32le(b[261:]) {fmt.eprintf("goal mismatch case=%d result=%d/%d threshold=%x/%x\n",k,out.value,b[259],out.threshold_bits,u32le(b[261:]));os.exit(3)}
 }
 fmt.println("cases=98304 function_outputs=294912 mismatches=0")
}
