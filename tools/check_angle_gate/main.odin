package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State {return r.State{u32le(b),int(u32le(b[4:])),u32le(b[8:])}}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<12 || u32le(raw)!=0x31474e41 || u32le(raw[4:])!=24 || u32le(raw[8:])!=4096 {os.exit(2)};defer delete(raw)
 if len(raw)!=12+24*(4+216*23+4096*96) {os.exit(2)}
 t,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(t)!=51000*4 {os.exit(2)};defer delete(t)
 table:[51000]i32;for &v,i in table {v=i32(u32le(t[i*4:]));if v<0 || v>65535 {os.exit(2)}}
 offset,cases,draws:=12,0,0
 for scenario in 0..<24 {
  input:g.Angle_Input;input.precision=n.Precision(u32le(raw[offset:]));offset+=4
  for side in 0..<2 {for cell in 0..<108 {c:=&input.corridor.cells[side][cell];c.count=i8(raw[offset]);offset+=1;for &p in c.players {p.slot=i8(raw[offset]);p.busy=i8(raw[offset+1]);offset+=2}}}
  for k in 0..<4096 {
   b:=raw[offset:];offset+=96;input.corridor.match_side=b[0];input.corridor.x=i8(b[1]);input.corridor.y=i8(b[2]);input.corridor.target_x=i8(b[3]);input.corridor.target_y=i8(b[4]);input.attribute=i8(b[5]);input.mode=b[6];input.output_present=b[7]!=0;input.output_byte=b[8];input.current_angle=i16(u16le(b[9:]));input.target_angle=i16(u16le(b[11:]));input.first=u32le(b[13:]);input.second=u32le(b[17:]);input.random=state(b[21:]);out,ok:=g.angle_gate(input,table[:]);o:=b[33:]
   mismatch:=!ok || u8(out.accepted)!=o[0] || out.output_byte!=o[1] || u8(out.threshold_called)!=o[2] || out.threshold!=i16(u16le(o[3:])) || out.random!=state(o[5:]) || out.draws.count!=u32le(o[17:])
   mismatch=mismatch || u8(out.box_called)!=b[94] || u8(out.box_result)!=b[95]
   d:=o[21:];draw:=out.draws.records[0];mismatch=mismatch || draw.site!=u32le(d) || draw.depth!=u32le(d[4:]) || draw.bound!=i32(u32le(d[8:])) || draw.result!=i32(u32le(d[12:])) || draw.before!=state(d[16:]) || draw.after!=state(d[28:])
   if mismatch {fmt.eprintf("angle mismatch scenario=%d query=%d ok=%v accepted=%v/%d output=%d/%d threshold=%d/%d draws=%d/%d\n",scenario,k,ok,out.accepted,o[0],out.output_byte,o[1],out.threshold,i16(u16le(o[3:])),out.draws.count,u32le(o[17:]));os.exit(3)}
   for j in 1..<8 {if out.draws.records[j]!=(r.Draw_Record{}) {os.exit(3)}}
   cases+=1;draws+=int(out.draws.count)
  }
 }
 fmt.printf("cases=%d mismatches=0 draws=%d\n",cases,draws)
}
