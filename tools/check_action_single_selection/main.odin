package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-single-selection mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=16+49152*152||u32le(raw)!=0x31535341||u32le(raw[4:])!=49152||u32le(raw[8:])!=152||u32le(raw[12:])!=0 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,selected,direct:=0,0,0
 modes:=[3]u32{24,53,64}
 for k in 0..<49152 {
  b:=raw[16+k*152:];if u32le(b)!=u32(k)||u32le(b[4:])!=modes[k%3]||u32le(b[12:])!=u32(k/3%256)||u32le(b[16:])!=0xdead0000|u32(k/3*73&255) {fail(k,"fixture")}
  out,ok:=g.action_single_selection(u32le(b[8:]),i8(u8(u32le(b[12:]))),i8(u8(u32le(b[16:]))),state(b[20:]),table[:],n.Precision(u32le(b[4:])))
  if !ok {fail(k,"domain")}
  if out.threshold!=i32(u32le(b[44:]))||u32(out.selected)!=u32le(b[48:])||out.random!=state(b[32:])||out.trace.count!=u32le(b[68:]) {fail(k,"threshold/selection/RNG")}
  if out.selected {
   selected+=1;if out.trace.count==1 {direct+=1}
   if u32(u8(out.code))!=u32le(b[52:])||out.severity!=i8(u8(u32le(b[56:])))||u32le(b[56:])!=u32le(b[16:])||u32le(b[60:])!=0x12340000||u32le(b[64:])!=0 {fail(k,"outgoing event arguments")}
  }else{for v in b[52:68] {if v!=0 {fail(k,"unexpected outgoing event")}}}
  for j in 0..<int(out.trace.count) {
   d:=out.trace.records[j];p:=b[72+j*40:]
   if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered RNG")}
  }
  for v in b[72+int(out.trace.count)*40:152] {if v!=0 {fail(k,"unused trace")}}
  total+=int(out.trace.count)
 }
 invalids:=[6]u32{0x7fc12345,0x7f800000,0xff800000,1,0x007fffff,0x5c800001}
 for invalid in invalids {
  _,ok:=n.action_event_threshold(invalid,.Bits_24);if ok {fail(0,"invalid factor accepted")}
 }
 _,ok:=g.action_single_selection(0,0,0,{index=51000},table[:],.Bits_24);if ok {fail(0,"invalid RNG accepted")}
 _,ok=g.action_single_selection(0,0,0,{},table[:],n.Precision(32));if ok {fail(0,"invalid precision accepted")}
 fmt.printf("cases=49152 selected=%d direct=%d RNG=%d mismatches=0\n",selected,direct,total)
}
