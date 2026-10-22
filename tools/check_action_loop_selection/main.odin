package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-loop-selection mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=16+49152*200||u32le(raw)!=0x31534c41||u32le(raw[4:])!=49152||u32le(raw[8:])!=200||u32le(raw[12:])!=0 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 modes:=[3]u32{24,53,64};total,events,early,doubles:=0,0,0,0
 for k in 0..<49152 {
  b:=raw[16+k*200:];if u32le(b)!=u32(k)||u32le(b[4:])!=modes[k%3]||u32le(b[8:])>1||u32le(b[68:])>1 {fail(k,"fixture")}
  input:g.Action_Loop_Selection_Input;input.side=u8(u32le(b[8:]));input.factor=u32le(b[12:]);input.commands[input.side]=i16(u16(u32le(b[16:])));input.kind[input.side]=i8(u8(u32le(b[20:])));input.severity[input.side]=i8(u8(u32le(b[24:])));input.tokens={u32le(b[28:]),u32le(b[32:])};input.match_mode=u8(u32le(b[36:]));input.random=state(b[40:]);input.precision=r.Precision(u32le(b[4:]))
  out,ok:=g.action_loop_selection(input,table[:]);if !ok {fail(k,"domain")}
  if out.threshold!=i32(u32le(b[64:]))||u32(out.early_return)!=u32le(b[68:])||out.count!=u32le(b[72:])||out.trace.count!=u32le(b[76:])||out.random!=state(b[52:]) {fail(k,"threshold/exit/count/RNG")}
  for j in 0..<int(out.count) {
   v:=out.events[j];p:=b[80+j*20:]
   if v.site!=u32le(p)||i32(v.code)!=i32(u32le(p[4:]))||i32(v.severity)!=i32(u32le(p[8:]))||v.source!=u32le(p[12:])||v.other!=u32le(p[16:]) {fail(k,"ordered outgoing events")}
  }
  for v in b[80+int(out.count)*20:120] {if v!=0 {fail(k,"unused events")}}
  for j in 0..<int(out.trace.count) {
   d:=out.trace.records[j];p:=b[120+j*40:]
   if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered RNG")}
  }
  for v in b[120+int(out.trace.count)*40:200] {if v!=0 {fail(k,"unused RNG")}}
  total+=int(out.trace.count);events+=int(out.count);early+=int(out.early_return);doubles+=int(out.count==2)
 }
 _,ok:=g.action_loop_selection({side=2},table[:]);if ok {fail(0,"invalid side accepted")}
 _,ok=g.action_loop_selection({precision=.Bits_24},table[:]);if ok {fail(0,"null current accepted")}
 _,ok=g.action_loop_selection({tokens={1,0},precision=.Bits_24,factor=0x7fc12345},table[:]);if ok {fail(0,"NaN factor accepted")}
 fmt.printf("cases=49152 events=%d early_returns=%d double_calls=%d RNG=%d mismatches=0\n",events,early,doubles,total)
}
