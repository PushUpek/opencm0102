package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u16le :: proc(b:[]u8)->u16{return u16(b[0])|u16(b[1])<<8}
fail :: proc(k,j:int){fmt.eprintf("parent prefix mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)}
 selected:int = -1
 if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0');if selected>=38400 {os.exit(1)}}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 PREFIX :: 204012
 if len(raw)!=PREFIX+38400*218 || u32le(raw)!=0x31504550 || u32le(raw[4:])!=38400 || u32le(raw[8:])!=218 {os.exit(2)}
 table:=make([]i32,51000);defer delete(table)
 for j in 0..<51000 {table[j]=i32(u32le(raw[12+j*4:]))}
 checked,updated,draws:int
 for k in 0..<38400 {
  if selected>=0 && selected!=k {continue};checked+=1
  b:=raw[PREFIX+k*218:];v:[16]u32;for j in 0..<16 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/768)||v[2]!=u32(k%3) {fail(k,0)}
  input:r.Parent_Event_Prefix_Input;input.source_present=v[5]!=0;input.aux_present=v[6]!=0;input.source_id=i32(v[3]);input.count=i32(v[4]);input.flag=u8(v[7]);precisions:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64};input.precision=precisions[v[2]]
  for j in 0..<3 {input.words[j]=i16(u16le(b[64+j*2:]))}
  state:=rng.State{v[10],int(v[8]),v[9]}
  out,ok:=r.parent_event_prefix(input,&state,table);if !ok {fail(k,1)}
  if v[11]==2 {
   repeated:=input;repeated.flag=out.flag;repeated.words=out.words
   again,again_ok:=r.parent_event_prefix(repeated,&state,table)
   if !again_ok || again.updated || again.trace.count!=0 || again.flag!=out.flag || again.words!=out.words {fail(k,2)}
  }
  for j in 0..<3 {if out.words[j]!=i16(u16le(b[70+j*2:])) {fail(k,70+j*2)}}
  if u32(out.flag)!=u32le(b[76:]) {fail(k,76)}
  for j in 0..<3 {
   d:=out.trace.records[j];off:=80+j*20
   values:=[5]u32{d.site,u32(d.bound),u32(d.result),u32(d.before.index),u32(d.after.index)}
   for value,i in values {if value!=u32le(b[off+i*4:]) {fail(k,off+i*4)}}
   for value,i in out.extended[j] {if value!=b[140+j*10+i] {fail(k,140+j*10+i)}}
   if u32(out.integers[j])!=u32le(b[170+j*4:]) {fail(k,170+j*4)}
   high:u32=0;if out.integers[j]<0 {high=0xffff_ffff};if high!=u32le(b[182+j*4:]) {fail(k,182+j*4)}
  }
  expected:=[6]u32{out.trace.count,3*u32(out.updated),u32(state.index),state.bias,state.crt,v[11]}
  for value,j in expected {if value!=u32le(b[194+j*4:]) {fail(k,194+j*4)}}
  draws+=int(out.trace.count);updated+=int(out.updated)
 }
 fmt.printf("cases=%d mismatches=0 updates=%d draws=%d\n",checked,updated,draws)
}
