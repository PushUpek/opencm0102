package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("reaction mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 prefix :: 12+51000*4
 if len(raw)!=prefix+7680*1354 || u32le(raw)!=0x3143524e || u32le(raw[4:])!=7680 || u32le(raw[8:])!=1354 {os.exit(2)}
 table:=make([]i32,51000);defer delete(table)
 for j in 0..<51000 {table[j]=i32(u32le(raw[12+j*4:]))}
 reactions:[5]int;draws:int
 for k in 0..<7680 {
  b:=raw[prefix+k*1354:];v:[12]u32
  for j in 0..<12 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k) {fail(k,0)}
  input:r.Notify_Reaction_Input
  input.message.first=v[1];input.message.kind=v[2];input.message.source_id=v[3];input.message.route=1
  input.message.names={100,101,102};input.message.source_word10=0x5a5a;input.message.source_word12=0x5a5a
  input.message.current={0x37,0x37,0x37,0x37,0x37,0x37,0x37,0x37};input.message.global_flag=0x42
  input.source59=u8(v[4]);input.source57=u8(v[5]);input.source5d=u8(v[6]);input.row12=u8(v[7]);input.row13=u8(v[8]);input.global_flags=u8(v[9])
  state:=rng.State{0x12345678,int(v[10]),v[11]}
  profile:=u32le(b[1254:])
  club:r.Notify_Reaction_Club_Input;club.reaction=input;club.manager_present=profile!=0;club.source_rel_present=profile!=1;club.manager_rel_present=profile!=2
  for j in 0..<6 {club.source_rel[j]=u32le(b[1258+j*4:]);club.manager_rel[j]=u32le(b[1282+j*4:])}
  result,ok:=r.notify_reaction_with_club(club,&state,table);out:=result.reaction
  if result.helper_trace!=u32le(b[68:]) {fail(k,68)}
  for j in 0..<6 {if result.source_rel[j]!=u32le(b[1306+j*4:]) || club.manager_rel[j]!=u32le(b[1330+j*4:]) {fail(k,1306+j*4)}}
  if !ok || u32le(b[48:])!=1 || state.index!=int(u32le(b[52:])) || state.bias!=u32le(b[56:]) || state.crt!=u32le(b[60:]) || out.trace.count!=u32le(b[64:]) {fail(k,1)}
  for j in 0..<4 {
   off:=72+j*20;d:=out.trace.records[j]
   if u32le(b[off:])!=d.site || i32(u32le(b[off+4:]))!=d.bound || i32(u32le(b[off+8:]))!=d.result || int(u32le(b[off+12:]))!=d.before.index || int(u32le(b[off+16:]))!=d.after.index {fail(k,2+j)}
  }
  for j in 0..<222 {if out.message[j]!=b[152+j] {fail(k,152+j)}}
  expected:[880]u8;for &byte in expected[:] {byte=0x69}
  expected[int(v[3])*31+0x12]=out.row12;expected[int(v[3])*31+0x13]=out.row13;expected[248+int(v[3])*79+12]=out.global_flags
  for j in 0..<880 {if expected[j]!=b[374+j] {fail(k,374+j)}}
  reaction:=i32(u32le(out.message[41:]));reactions[int(reaction+1)]+=1;draws+=int(out.trace.count)
 }
 fmt.printf("cases=7680 mismatches=0 draws=%d reactions=%v\n",draws,reactions)
}
