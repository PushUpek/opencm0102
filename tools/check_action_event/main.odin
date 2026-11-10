package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State {return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-event mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+24576*1140||u32le(raw)!=0x31564541||u32le(raw[4:])!=24576||u32le(raw[8:])!=1140 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,entries,setters:=0,0,0
 for k in 0..<24576 {
  b:=raw[12+k*1140:];if u32le(b)!=u32(k) {fail(k,"id")}
  input:g.Action_Event_Input;input.precision=r.Precision(u32le(b[4:]));input.code=u32le(b[8:]);input.severity=u32le(b[12:]);input.source_token=u32le(b[16:]);input.other_token=u32le(b[20:]);input.info2d=i8(i32(u32le(b[24:])));input.counter=i16(i32(u32le(b[28:])));input.match_flag=u8(u32le(b[36:]));input.other31=i16(i32(u32le(b[44:])));input.random=state(b[52:]);copy(input.player[:],b[88:534])
  out,ok:=g.action_event(input,table[:]);if !ok {fail(k,"domain")}
  check_low_engine(k,input,b,table[:])
  for v,i in out.player {if v!=b[534+i] {fmt.eprintf("player offset=%x expected=%x actual=%x\n",i,b[534+i],v);fail(k,"player")}}
  if out.counter!=i16(i32(u32le(b[32:])))||out.match_flag!=u8(u32le(b[40:]))||out.other31!=i16(i32(u32le(b[48:]))) {fail(k,"counter/flag/alias")}
  if out.random!=state(b[64:]) {fail(k,"final RNG")}
  if u32(out.entered)!=u32le(b[76:])||out.setter_calls!=u32le(b[80:])||out.draws.count!=u32le(b[84:]) {fail(k,"entry/setter/draw counts")}
  for j in 0..<int(out.draws.count) {
   d:=out.draws.records[j];p:=b[980+j*40:]
   if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered RNG")}
  }
  total+=int(out.draws.count);entries+=int(out.entered);setters+=int(out.setter_calls)
  if out.entered {
   unsupported:=input;unsupported.code=0
   _,accepted:=g.action_event(unsupported,table[:]);if accepted {fail(k,"positive-code rejection")}
   unsupported=input;unsupported.player[0x4d]=0;unsupported.player[0x4e]=0;unsupported.player[0x4f]=0xc0;unsupported.player[0x50]=0x7f
   _,accepted=g.action_event(unsupported,table[:]);if accepted {fail(k,"nonfinite rejection")}
  }
 }
 fmt.printf("cases=24576 entries=%d setters=%d RNG=%d mismatches=0\n",entries,setters,total)
 if low_engine_cases!=24{fail(0,"low engine coverage")}
 if low_engine_state!=nil{free(low_engine_state)}
 fmt.printf("low_engine_calls=%d mismatches=0\n",low_engine_cases)
}
