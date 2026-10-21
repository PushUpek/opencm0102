package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,what:string){fmt.eprintf("action-prefix mismatch case=%d %s\n",k,what);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+12288*540 || u32le(raw)!=0x31525041 || u32le(raw[4:])!=12288 || u32le(raw[8:])!=540 {os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 accepted,rejected,adjusts,zero_bounds:=0,0,0,0
 for k in 0..<12288 {
  b:=raw[12+k*540:];if u32le(b)!=u32(k) {fail(k,"id")}
  input:g.Action_Prefix_Input;input.roster.precision=r.Precision(u32le(b[4:]));input.source_is_current=u32le(b[8:])!=0;input.argument=u8(u32le(b[12:]));input.source_side=u8(u32le(b[16:]));input.field4d=u32le(b[20:]);input.random=state(b[32:]);input.counters={b[56],b[57]}
  for i in 0..<40 {input.roster.has_record[i]=u32le(b[24+(i/20)*4:])&(u32(1)<<uint(i%20))!=0;input.roster.field1a2[i]=u32le(b[60+i*4:]);input.roster.record5d[i]=i8(b[220+i])}
  out,valid:=g.action_prefix(input,table[:]);if !valid {fail(k,"domain")}
  if out.continuation!=(u32le(b[424:])!=0) || out.stack_delta!=i32(u32le(b[428:])) {fail(k,"exit/stack")}
  if out.random!=state(b[44:]) || out.counters!=([2]u8{b[58],b[59]}) {fail(k,"state/counters/helper")}
  side_called:=out.continuation && input.argument!=0
  if u32le(b[420:])!=u32(side_called) {fail(k,"side helper calls")}
  expected_calls:u32
  if side_called {for i in 0..<20 {if input.roster.has_record[int(u8(input.source_side==0))*20+i] {expected_calls+=1}}}
  if out.roster.calls!=expected_calls {fail(k,"player helper calls")}
  for v,i in out.roster.field1a2 {if v!=u32le(b[260+i*4:]) {fail(k,"field1a2")}}
  if out.continuation {
   accepted+=1;if input.argument!=0 {adjusts+=1}
   if out.ebp!=u32le(b[436:]) || u32le(b[440:])!=0 || u32le(b[432:])!=(0xa1b2c300|u32(out.bl)) {fail(k,"EBP/EDI/EBX")}
   for known,i in out.frame_known {if known && out.local_frame[i]!=b[444+i] {fail(k,"known frame bytes")}}
  }else{rejected+=1}
  if out.draws.count!=1 {fail(k,"draw count")};draw:=out.draws.records[0]
  if draw.site!=u32le(b[500:]) || draw.depth!=u32le(b[504:]) || draw.bound!=i32(u32le(b[508:])) || draw.result!=i32(u32le(b[512:])) || draw.before!=state(b[516:]) || draw.after!=state(b[528:]) {fail(k,"ordered RNG")}
  if out.bound!=draw.bound || out.first_result!=draw.result {fail(k,"RNG contract")}
  if draw.bound==0 {zero_bounds+=1}
 }
 fmt.printf("cases=12288 accepted=%d rejected=%d adjust_branches=%d zero_bounds=%d RNG=12288 mismatches=0\n",accepted,rejected,adjusts,zero_bounds)
}
