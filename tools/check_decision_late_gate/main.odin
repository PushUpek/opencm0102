package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
import rec "../../src/sim/records"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
state :: proc(b:[]u8)->r.State {return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,kind:string){fmt.eprintf("late-gate mismatch case=%d kind=%s\n",k,kind);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<16 || u32le(raw)!=0x31474c44 || u32le(raw[8:])!=768 || u32le(raw[12:])!=44 {os.exit(2)};defer delete(raw)
 tr,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(tr)!=51000*4 {os.exit(2)};defer delete(tr)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tr[i*4:]))}
 count:=int(u32le(raw[4:]));if count!=24576 {os.exit(2)}
 pos:=16;draws,contexts,fixtures,early,adjusted:=0,0,0,0,0
 for k in 0..<count {
  if pos+2148>len(raw) {os.exit(2)};row:=raw[pos:pos+56];b:=raw[pos:pos+2148];before:=b[56:824];after:=b[824:1592];pos+=2148
  dc:=int(u32le(row[28:]));if dc>8 || pos+dc*44>len(raw) {os.exit(2)}
  input:g.Decision_Late_Input;input.state=i8(b[2039]);input.clock=i16(u16le(b[2040:]));input.record5c=i8(b[2038]);input.ebx=u32le(row[8:]);input.random=state(row[32:]);input.precision=r.Precision(u32le(row[4:]));copy(input.frame[:],before);copy(input.source[:],b[1592:2038])
  side:=input.source[0x27];if side>1 || side!=u8(u32le(row[8:])) {fail(k,"side")}
  clubs:=[1]rec.External_Club{{id=0,parent_id=0,competition=0}};competitions:=[1]rec.External_Competition{{year=2001}};availability:[17][2]u8;blocks:[17][2]u32
  availability[16][0]=b[2139];blocks[16]={u32le(b[2131:]),u32le(b[2135:])}
  fixture:=b[2042:2122]
  input.eligibility={graph={clubs=clubs[:],competitions=competitions[:],availability=availability[:],base_count=128,generated_count=4,year=2001,subject=0},calendar_blocks=blocks[:],side=side,fixture_type=fixture[0x3a],fixture_byte=fixture[0x40]}
  input.eligibility.side_state[side]=b[2126];input.eligibility.side_flags[side]=u32le(b[2127:])
  input.score={side=side,mode=1,home=b[2122],away=b[2123],previous_home=fixture[0x4b],previous_away=fixture[0x4c],fixture_type=i16(u16le(fixture[0x30:])),flags=u16le(fixture[0x38:]),period=i16(u16le(b[2124:]))}
  model,valid:=g.decision_late_gate(input,table[:]);if !valid {fail(k,"domain")}
  if model.fixture_called!=(u32le(b[2140:])!=0) || model.context_called!=(u32le(b[2144:])!=0) {fail(k,"helper calls")}
  if model.ebx!=u32le(row[12:]) || model.exit_address!=u32le(row[16:]) || model.stack_delta!=i32(u32le(row[20:])) || model.pushed_argument!=u32le(row[24:]) {fail(k,"EBX/exit/stack")}
  if model.random!=state(row[44:]) || int(model.draws.count)!=dc {fail(k,"RNG/count")}
  for value,j in model.frame {if value!=after[j] {fmt.eprintf("offset=%x actual=%x expected=%x\n",j,value,after[j]);fail(k,"complete frame")}}
  for j in 0..<dc {a:=raw[pos+j*44:];d:=model.draws.records[j];if d.site!=u32le(a) || d.depth!=u32le(a[4:]) || u32le(a[8:])!=0xffffffff || d.bound!=i32(u32le(a[12:])) || d.result!=i32(u32le(a[16:])) || d.before!=state(a[20:]) || d.after!=state(a[32:]) {fail(k,"RNG event")}}
  pos+=dc*44;draws+=dc
  if model.fixture_called {fixtures+=1};if model.context_called {contexts+=1};if model.stack_delta== -4 {early+=1};if model.adjusted {adjusted+=1}
 }
 if pos!=len(raw) || draws==0 || contexts==0 || fixtures==0 || early==0 || adjusted==0 {fmt.eprintf("coverage draws=%d fixtures=%d contexts=%d early=%d adjusted=%d\n",draws,fixtures,contexts,early,adjusted);os.exit(2)}
 fmt.printf("late-gate cases=%d draws=%d fixtures=%d contexts=%d early=%d adjusted=%d mismatches=0\n",count,draws,fixtures,contexts,early,adjusted)
}
