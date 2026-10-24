package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)}
 selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+8000*236||u32le(raw)!=0x31485443||u32le(raw[4:])!=8000||u32le(raw[8:])!=236 {os.exit(2)}
 for k in 0..<8000 {
  if selected>=0&&selected!=k {continue}
  b:=raw[12+k*236:];v:[59]u32;for j in 0..<59 {v[j]=u32le(b[j*4:])}
  out,ok:=r.crt_heap_contract(v[2],v[3],v[4],v[5],v[6]);if !ok||v[0]!=u32(k)||v[1]!=u32(k/8) {os.exit(3)}
  values:=[4]u32{out.success,out.old_live,out.preserved,out.count}
  for value,j in values {if value!=v[7+j] {fmt.eprintf("CRT case=%d field=%d got=%x expected=%x\n",k,j,value,v[7+j]);os.exit(3)}}
  for ev,j in out.events {if ev.kind!=v[11+j*3]||ev.size!=v[12+j*3]||ev.result!=v[13+j*3] {fmt.eprintf("CRT event case=%d event=%d got=%v expected=%v\n",k,j,ev,v[11+j*3:14+j*3]);os.exit(3)}}
 }
 if selected>=0&&selected>=8000 {os.exit(1)}
 fmt.println("cases=8000 domains=1000 mismatches=0")
}
