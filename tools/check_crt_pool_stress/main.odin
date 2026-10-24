package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+32*56||u32le(raw)!=0x31535043||u32le(raw[4:])!=32||u32le(raw[8:])!=56 {os.exit(2)}
 for k in 0..<32 {v:[14]u32;for j in 0..<14 {v[j]=u32le(raw[12+k*56+j*4:])};o,ok:=r.crt_pool_init_contract(v[1],v[4]);if !ok||v[0]!=u32(k) {os.exit(3)};want:=[5]u32{o.success,o.heap_calls,o.reserves,o.commits,o.releases};for value,j in want {if value!=v[5+j] {os.exit(3)}}
  small,heap,preserved,freed:u32
  if k<24 {if v[2]<=(v[1]==2?480:1016) {small=v[3]} else {heap=v[3]};preserved=v[3]/4*(v[2]/2+v[2]);freed=v[3]}
  expected:=[4]u32{small,heap,preserved,freed};for value,j in expected {if value!=v[10+j] {fmt.eprintf("pool case=%d field=%d model=%d native=%d\n",k,j,value,v[10+j]);os.exit(3)}}
 };fmt.println("cases=32 mismatches=0; native byte preservation and ownership guards passed")
}
