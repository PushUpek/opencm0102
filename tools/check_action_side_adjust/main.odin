package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k:int,what:string){fmt.eprintf("side-adjust mismatch case=%d %s\n",k,what);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+12288*384 || u32le(raw)!=0x31415341 || u32le(raw[4:])!=12288 || u32le(raw[8:])!=384 {os.exit(2)};defer delete(raw)
 calls,changed:=0,0
 for k in 0..<12288 {
  b:=raw[12+k*384:];if u32le(b)!=u32(k) {fail(k,"id")}
  input:g.Action_Side_Adjust_Input;input.precision=n.Precision(u32le(b[4:]));input.side=u8(u32le(b[8:]))
  for i in 0..<40 {input.has_record[i]=u32le(b[12+(i/20)*4:])&(u32(1)<<uint(i%20))!=0;input.field1a2[i]=u32le(b[20+i*4:]);input.record5d[i]=i8(b[180+i])}
  out,valid:=g.action_side_adjust(input);if !valid {fail(k,"domain")}
  if out.calls!=u32le(b[380:]) {fail(k,"calls")};calls+=int(out.calls)
  for v,i in out.field1a2 {if v!=u32le(b[220+i*4:]) {fail(k,"field1a2")};if v!=input.field1a2[i] {changed+=1}}
 }
 fmt.printf("cases=12288 field_comparisons=491520 helper_calls=%d changed_fields=%d mismatches=0\n",calls,changed)
}
