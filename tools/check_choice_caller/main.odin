package main
import "core:os"
import "core:fmt"
import r "../../src/sim/random"
import n "../../src/sim/numeric"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64 {return u64(u32le(b))|u64(u32le(b[4:]))<<32}
state :: proc(b:[]u8)->r.State {return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,kind:string){fmt.eprintf("choice acquisition mismatch case=%d kind=%s\n",k,kind);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<32 || u32le(raw)!=0x4c484343 || u32le(raw[4:])!=3492 || u32le(raw[8:])!=1048576 || u32le(raw[12:])!=44 || u32le(raw[16:])!=26 || u32le(raw[20:])!=16 || u32le(raw[24:])!=36 || u32le(raw[28:])!=440 {os.exit(2)};defer delete(raw)
 table_raw,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(table_raw)!=51000*4 {os.exit(2)};defer delete(table_raw)
 table:[51000]i32;for &v,i in table {v=i32(u32le(table_raw[i*4:]))}
 pos:=32;total_draws,total_numeric:=0,0
 for k in 0..<3492 {
  if pos+96>len(raw) {os.exit(2)};b:=raw[pos:pos+96];pos+=96;arena_size:=int(u32le(b[80:]));if (arena_size!=131072 && arena_size!=1048576) || pos+arena_size>len(raw) {os.exit(2)};input:=raw[pos:pos+arena_size];pos+=arena_size
  if u32le(b)!=u32(k) || u32le(b[64:])!=0xa5 || u32le(b[68:])!=0 {fail(k,"metadata")}
  precision:=n.Precision(u32le(b[4:]));if precision!=.Bits_24 && precision!=.Bits_53 && precision!=.Bits_64 {fail(k,"precision")}
  dc,nc:=int(u32le(b[72:])),int(u32le(b[76:]));if dc<2 || dc>65536 || nc>65536 || pos+dc*44+nc*26>len(raw) {os.exit(2)}
  ds:=raw[pos:pos+dc*44];pos+=dc*44;ns:=raw[pos:pos+nc*26];pos+=nc*26;pc:=int(u32le(b[84:]));if pc>64 || pos+pc*16>len(raw) {os.exit(2)};ps:=raw[pos:pos+pc*16];pos+=pc*16;ec:=int(u32le(b[88:]));if ec>256 || pos+ec*36>len(raw) {os.exit(2)};es:=raw[pos:pos+ec*36];pos+=ec*36;ic:=int(u32le(b[92:]));if ic>40 || pos+ic*440>len(raw) {os.exit(2)};is:=raw[pos:pos+ic*440];pos+=ic*440;initial:=check_initial(input,is,k,precision);gates:=check_external(input,es,is,ns,ds,k,precision,initial,table[:],i8(u32le(b[8:])),i8(u32le(b[12:])),i8(u32le(b[16:])));current:=state(b[28:]);index:=0
  lane_checked,action_checked,tactic_checked:[40]bool
  for index<=dc {
   for j in 0..<ic {event:=is[j*440:];if int(u32le(event[160:]))==index {candidate:=u32le(event);if state(event[148:])!=current {fail(k,"lane RNG continuity")};lane_checked[candidate]=true}}
   for j in 0..<ic {event:=is[j*440:];if int(u32le(event[232:]))==index {candidate:=u32le(event);if state(event[220:])!=current {fail(k,"action RNG continuity")};action_checked[candidate]=true}}
   for j in 0..<ic {event:=is[j*440:];if int(u32le(event[296:]))==index {candidate:=u32le(event);if state(event[284:])!=current {fail(k,"tactic-one RNG continuity")};tactic_checked[candidate]=true}}
   if index==dc {break}
   d:=ds[index*44:];if u32le(d[4:])!=0 || state(d[20:])!=current {fail(k,"root RNG continuity")}
   bound:=i32(u32le(d[12:]));if u32le(d)==0x6c7293 {candidate:=u32le(d[8:]);if candidate>=40 || !gates[candidate].called || gates[candidate].bound!=bound {fail(k,"independent gate RNG bound")};bound=gates[candidate].bound}
   trace:r.Draw_Trace;_,ok:=r.bounded_traced(&current,table[:],bound,precision,&trace,u32le(d));if !ok || index+int(trace.count)>dc {fail(k,"RNG reconstruction")}
   for j in 0..<int(trace.count) {
    expected:=trace.records[j];actual:=ds[(index+j)*44:];candidate:=u32le(actual[8:]);if candidate!=0xffffffff && candidate>=40 {fail(k,"candidate tag")}
    if expected.site!=u32le(actual) || expected.depth!=u32le(actual[4:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fail(k,"RNG event")}
   };index+=int(trace.count)
  }
  for j in 0..<ic {if !lane_checked[u32le(is[j*440:])] || !action_checked[u32le(is[j*440:])] || !tactic_checked[u32le(is[j*440:])] {fail(k,"lane checkpoint draw cursor")}}
  if current!=state(b[40:]) {fail(k,"final RNG")}
  for j in 0..<nc {
   d:=ns[j*26:];site:=u32le(d);candidate:=u32le(d[4:]);if site<0x6c6a30 || site>=0x6c875c || candidate>=40 {fail(k,"numeric site/tag")}
   if site==0x6c6e5b || site==0x6c6ecd {
    if !initial.seen[candidate] {fail(k,"numeric without initial checkpoint")};out:=initial.results[candidate];v,valid:=f80_fixed(d[8:18],64);expected:=out.numeric.distance_raw<<16
    if site==0x6c6ecd {if !out.numeric.quality_called {fail(k,"unexpected initial quality")};expected=out.numeric.quality_raw}
    if !valid || v!=expected {fail(k,"initial raw arithmetic")}
   }
   f:=d[8:18];exponent:=int(u16(f[8])|u16(f[9]&0x7f)<<8);if exponent==0x7fff {fail(k,"nonfinite numeric")}
   shift:=exponent-16383-63;v:=i128(u64le(f));if shift>=0 {if shift>63 {fail(k,"numeric overflow")};v<<=uint(shift)}else{if shift< -127 {v=0}else{v>>=uint(-shift)}}
   if f[9]&0x80!=0 {v= -v};if v< -9223372036854775808 || v>9223372036854775807 || i64(v)!=transmute(i64)u64le(d[18:]) {fail(k,"ftol")}
  }
  check_full_caller(input,b,ds,ps,is,k,precision,table[:])
  selected:=u32le(b[52:]);side:=u32(input[0x8eae]);subject:=side*20
  initial_score:=3*(i32(i16(u16(input[0x4796+int(subject)*446+0x29])|u16(input[0x4796+int(subject)*446+0x2a])<<8))-1000)-i32(u32le(ds[16:]))
  // The two unconditional startup draws are never recursive (bound 500).
  if u32le(ds)!=0x6c6ac1 || u32le(ds[44:])!=0x6c6ae3 || i32(u32le(ds[12:]))!=500 || i32(u32le(ds[56:]))!=500 {fail(k,"startup draws")};initial_score+=i32(u32le(ds[60:]))
  before_outputs:=u32le(b[20:]);best:=g.Choice_Reduction{score=initial_score,outputs={u8(before_outputs),u8(before_outputs>>8),u8(before_outputs>>16),u8(before_outputs>>24)}}
  for j in 0..<pc {
   p:=ps[j*16:];candidate:=u32le(p);outputs:=u32le(p[4:]);old:=i32(u32le(p[8:]));proposed:=i32(u32le(p[12:]));if old!=best.score || candidate>=40 || candidate==subject || candidate/20!=side {fail(k,"proposal continuity/identity")}
   for t in 0..<ic {event:=is[t*440:];if u32le(event)==candidate && u32le(event[316:])==0 {fail(k,"rejected tactic-one proposal")}}
   _,ok:=g.choice_consider(&best,u8(candidate),{u8(outputs),u8(outputs>>8),u8(outputs>>16),u8(outputs>>24)},proposed);if !ok {fail(k,"proposal domain")}
  }
  best_outputs:=u32(best.outputs[0])|u32(best.outputs[1])<<8|u32(best.outputs[2])<<16|u32(best.outputs[3])<<24
  if best.score!=i32(u32le(b[60:])) || best_outputs!=u32le(b[56:]) || best.candidate_token!=selected {fail(k,"winner reduction")}
  if selected==0 {if u32le(b[56:])!=u32le(b[20:]) || i32(u32le(b[60:]))!=initial_score {fail(k,"no-winner outputs")}} else {
   if selected>40 || selected-1==subject || (selected-1)/20!=side || i8(input[0x4796+int(selected-1)*446+0x19])<0 || i32(u32le(b[60:]))<=initial_score {fail(k,"winner identity/score")}
  }
  total_draws+=dc;total_numeric+=nc
 }
 if pos!=len(raw) {os.exit(2)}
 fmt.printf("cases=3492 RNG_events=%d numeric_events=%d mismatches=0 (independent full caller; bounded fixture domain)\n",total_draws,total_numeric)
}
