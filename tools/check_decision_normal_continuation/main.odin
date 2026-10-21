package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
fixed :: proc(b:[]u8)->(v:i128,ok:bool){m:=u64le(b);e:=int(u16(b[8])|u16(b[9]&127)<<8);if e==0x7fff {return 0,false};if m==0 {return 0,true};shift:=e-16383-63+40;if shift>=0 {if shift>63 {return 0,false};v=i128(m)<<uint(shift)}else{right:= -shift;if right>=64 || m&((u64(1)<<uint(right))-1)!=0 {return 0,false};v=i128(m>>uint(right))};if b[9]&128!=0 {v= -v};return v,true}
fail :: proc(k:int,what:string){fmt.eprintf("normal-continuation mismatch case=%d %s\n",k,what);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+24576*2052 || u32le(raw)!=0x31434e44 || u32le(raw[4:])!=24576 || u32le(raw[8:])!=2052 {os.exit(2)};defer delete(raw)
 ratios,roles,numerics,halves:=0,0,0,0
 for k in 0..<24576 {
  b:=raw[12+k*2052:];if u32le(b)!=u32(k) {fail(k,"id")};input:g.Decision_Normal_Input;input.precision=n.Precision(u32le(b[4:]));copy(input.source[:],b[8:454]);copy(input.frame[:],b[498:1266])
  for side in 0..<2 {for j in 0..<11 {at:=454+side*22+j*2;input.tactics[side][j]=u16(b[at])|u16(b[at+1])<<8}}
  out,valid:=g.decision_normal_continuation(input);if !valid {fail(k,"domain")}
  for v,j in out.frame {if v!=b[1266+j] {fail(k,"full frame")}}
  if u32(out.role_called)!=u32le(b[2034:]) || u32(out.numeric_called)!=u32le(b[2038:]) {fail(k,"helper calls")}
  if out.numeric_called {v,ok:=fixed(b[2042:2052]);if !ok || v!=out.numeric_raw {fail(k,"numeric raw")};numerics+=1}
  if out.ratio_adjusted {ratios+=1};if out.role_called {roles+=1};if out.half_adjusted {halves+=1}
 }
 fmt.printf("cases=24576 ratio_adjustments=%d role_calls=%d numeric_calls=%d half_adjustments=%d mismatches=0\n",ratios,roles,numerics,halves)
}
