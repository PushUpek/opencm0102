package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(data)<4 {os.exit(2)};defer delete(data)
 tb,e2:=os.read_entire_file(os.args[2],context.allocator);if e2!=nil || len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=transmute(i32)u32le(tb[i*4:])}
 count:=int(u32le(data));if len(data)!=4+count*104 {os.exit(2)}
 comparisons:=0
 for i in 0..<count {
  b:=data[4+i*104:][:104]
  aux:p.Auxiliary_Bytes;for &v,j in aux {v=b[j]}
  field:=transmute(f32)u32le(b[10:])
  state:=rng.State{u32le(b[14:]),int(u32le(b[18:])),u32le(b[22:])}
  rolls,ok:=p.auxiliary_rolls(aux,field,&state,table[:],.Bits_53);if !ok {os.exit(3)}
  for v,j in rolls.values {if v!=b[26+j] {fmt.eprintf("call=%d byte=%d actual=%d expected=%d\n",i,j,v,b[26+j]);os.exit(4)};comparisons+=1}
  for v,j in rolls.bounds {if v!=transmute(i32)u32le(b[36+j*4:]) {fmt.eprintf("call=%d bound=%d mismatch\n",i,j);os.exit(5)};comparisons+=1}
  for v,j in ([3]u32{state.crt,u32(state.index),state.bias}) {if v!=u32le(b[92+j*4:]) {fmt.eprintf("call=%d state=%d mismatch\n",i,j);os.exit(6)};comparisons+=1}
 }
 fmt.printf("calls=%d comparisons=%d mismatches=0\n",count,comparisons)
}
