package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("record gate mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+10240*256 || u32le(raw)!=0x31524750 || u32le(raw[4:])!=10240 || u32le(raw[8:])!=256 {os.exit(2)}
 hits,iters:int
 for k in 0..<10240 {
  b:=raw[12+k*256:];v:[10]u32;for j in 0..<10 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/1024) {fail(k,0)}
  input:r.Player_Record_Gate_Input
  input.source_id=v[2];input.flags=u8(v[3]);input.list_present=v[4]!=0;input.head=v[5];input.cursor=v[6];input.output_present=v[7]!=0;input.output_token=0x12345678
  for j in 0..<8 {input.nodes[j]={u32le(b[40+j*8:]),u32le(b[44+j*8:])};input.rows[j]={u32le(b[104+j*12:]),u32le(b[108+j*12:]),u8(u32le(b[112+j*12:]))}}
  out,ok:=r.player_record_gate(input);if !ok {fail(k,1)}
  data_a:=0x12340000+u32(k);data_b:=0x56780000+u32(k);mask_a:u32=0x999;mask_b:u32=0x888
  if k%2!=0 {mask_a=0x20};if k%3!=0 {mask_b=0x20}
  player_flags:u32=0x20
  if v[8]!=0 {
   player_flags &= ~v[9]
   if mask_a==v[9] {data_a=0xffff_ffff;mask_a=0xffff_ffff} else if mask_b==v[9] {data_b=0xffff_ffff;mask_b=0xffff_ffff}
  }
  expected:=[14]u32{u32(out.found),out.cursor,u32(out.flags),out.output_token,out.matched,out.lookup_calls,out.iterator_calls,v[8],player_flags,v[8],data_a,mask_a,data_b,mask_b}
  for value,j in expected {if value!=u32le(b[200+j*4:]) {fail(k,200+j*4)}}
  if out.found {hits+=1};iters+=int(out.iterator_calls)
 }
 fmt.printf("cases=10240 mismatches=0 hits=%d iterator_calls=%d\n",hits,iters)
}
