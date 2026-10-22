package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
put32 :: proc(b:[]u8,v:u32){for j in 0..<4 {b[j]=u8(v>>uint(j*8))}}
fail :: proc(k:int,s:string){fmt.eprintf("action-loop-correction mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=16+49152*88||u32le(raw)!=0x31434c41||u32le(raw[4:])!=49152||u32le(raw[8:])!=88||u32le(raw[12:])!=0 {os.exit(2)}
 modes:=[3]u32{24,53,64};other_count,own_count,changed_severity:=0,0,0
 for k in 0..<49152 {
  b:=raw[16+k*88:];if u32le(b)!=u32(k)||u32le(b[4:])!=modes[k%3]||u32le(b[8:])>1||u32le(b[12:])>7||u32le(b[84:])!=1 {fail(k,"fixture/boundary")}
  input:g.Action_Loop_Correction_Input;input.side=u8(u32le(b[8:]));input.designated=u32le(b[48:]);input.precision=n.Precision(u32le(b[4:]))
  for side in 0..<2 {
   input.commands[side]=i16(u16(u32le(b[16+side*4:])));input.factors[side]=u32le(b[24+side*4:]);input.severity[side]=i8(u8(u32le(b[32+side*4:])));input.tokens[side]=u32le(b[40+side*4:])
   put32(input.players[side][0x79:],u32le(b[52+side*4:]));put32(input.players[side][0xd9:],u32le(b[60+side*4:]))
  }
  out,ok:=g.action_loop_correction(input);if !ok {fail(k,"domain")}
  for side in 0..<2 {
   if out.factors[side]!=u32le(b[68+side*4:])||i32(out.severity[side])!=i32(u32le(b[76+side*4:])) {fmt.eprintf("side=%d actual=%08x expected=%08x sev=%d expectedsev=%d\n",side,out.factors[side],u32le(b[68+side*4:]),out.severity[side],i32(u32le(b[76+side*4:])));fail(k,"factor/severity")}
  }
  if out.other_adjusted!=(input.tokens[input.side]==input.designated&&input.tokens[1-input.side]!=0)||out.own_adjusted!=(input.commands[input.side]==5) {fail(k,"branch predicates")}
  other_count+=int(out.other_adjusted);own_count+=int(out.own_adjusted);changed_severity+=int(out.severity!=input.severity)
  if !out.other_adjusted&&!out.own_adjusted {
   ignored:=input;ignored.factors[input.side]=0x7fcfffff;ignored.players[input.side][0x79]=0xff
   if ignored.tokens[0]==ignored.tokens[1] {ignored.players[1-input.side]=ignored.players[input.side]}
   untouched,valid:=g.action_loop_correction(ignored);if !valid||untouched.factors!=ignored.factors||untouched.severity!=input.severity {fail(k,"ignored fields inspected")}
  }
 }
 _,bad:=g.action_loop_correction({side=2,precision=.Bits_24});if bad {fail(0,"invalid side accepted")}
 _,bad=g.action_loop_correction({tokens={1,0},precision=n.Precision(32)});if bad {fail(0,"invalid precision accepted")}
 _,bad=g.action_loop_correction({tokens={0,1},precision=.Bits_24});if bad {fail(0,"null current accepted")}
 _,_,bad=n.action_loop_correction(0x3f800000,0,1,0,0x7fc12345,0,true,.Bits_24);if bad {fail(0,"reached NaN other D9 accepted")}
 fmt.printf("cases=49152 other_adjusted=%d own_adjusted=%d severity_changed=%d mismatches=0\n",other_count,own_count,changed_severity)
}
