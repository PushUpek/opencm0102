package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import rec "../../src/sim/records"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-severity mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 base::16+3328+1024*8
 if len(raw)!=base+24576*484||u32le(raw)!=0x31565341||u32le(raw[4:])!=24576||u32le(raw[8:])!=484||u32le(raw[12:])!=1024 {os.exit(2)}
 classes:=raw[16:16+3328]
 patterns:=[4]u32{0,0x12345600,0xffffff00,0x80000000}
 for k in 0..<1024 {
  b:=raw[16+3328+k*8:];argument:=u32le(b)
  expected_argument:=patterns[k/256]|u32(k%256)
  if argument!=expected_argument {fail(k,"class argument")}
  value,ok:=rec.injury_class(argument,classes);if !ok||u32(u8(value))!=u32le(b[4:]) {fail(k,"injury class")}
 }
 _,short_ok:=rec.injury_class(0,classes[:3327]);if short_ok {fail(0,"short table accepted")}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,full_returns:=0,0
 for k in 0..<24576 {
  b:=raw[base+k*484:];if u32le(b)!=u32(k)||u32le(b[8:])>1 {fail(k,"id/mode")}
  initial:=state(b[32:]);precision:=r.Precision(u32le(b[4:]));out:g.Action_Severity_Result;ok:bool
  if u32le(b[8:])==1 {
   out,ok=g.action_event_empty({u32le(b[12:]),u32le(b[20:])},initial,table[:],precision);full_returns+=1
  }else{out,ok=g.action_severity_prefix(initial,table[:],precision)}
  if !ok {fail(k,"domain")}
  if out.random!=state(b[44:])||out.draw_count!=u32le(b[80:]) {fail(k,"RNG/count")}
  for side in 0..<2 {
   if i32(out.severity[side])!=i32(u32le(b[56+side*4:]))||i32(out.injury_kind[side])!=i32(u32le(b[64+side*4:]))||out.factor_bits[side]!=u32le(b[72+side*4:]) {fail(k,"locals")}
  }
  for j in 0..<int(out.draw_count) {
   d:=out.draws[j];p:=b[84+j*40:]
   if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered RNG")}
  }
  // The fixed record's unused trace capacity is required to remain zero.
  for byte in b[84+int(out.draw_count)*40:484] {if byte!=0 {fail(k,"unused trace")}}
  total+=int(out.draw_count)
 }
 _,bad:=g.action_event_empty({1,0},{},table[:],.Bits_24);if bad {fail(0,"nonempty accepted")}
 _,invalid:=g.action_severity_prefix({index=51000},table[:],.Bits_24);if invalid {fail(0,"invalid RNG accepted")}
 _,invalid=g.action_severity_prefix({},table[:],r.Precision(32));if invalid {fail(0,"invalid precision accepted")}
 fmt.printf("cases=24576 full_empty_returns=%d classification_cases=1024 RNG=%d mismatches=0\n",full_returns,total)
}
