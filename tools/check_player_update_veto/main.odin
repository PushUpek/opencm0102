package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("veto mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+20480*128 || u32le(raw)!=0x31565055 || u32le(raw[4:])!=20480 || u32le(raw[8:])!=128 {os.exit(2)}
 vetoes,parent:int
 for k in 0..<20480 {
  b:=raw[12+k*128:];v:[20]u32;for j in 0..<20 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/2048) {fail(k,0)}
  input:r.Player_Update_Veto_Input
  input.source_id=v[2];input.source57=u8(v[3]);input.source59=u8(v[4]);input.source5a=u8(v[5]);input.source5b=u8(v[6]);input.source5d=u8(v[7]);input.morale=u8(v[8]);input.player4e=u8(v[9]);input.aux_present=v[10]!=0;input.aux_word=u16(v[11]);input.flags=v[12];input.player40=v[13];input.club_cf_is_source=v[14]!=0;input.club_d3_is_source=v[15]!=0
  if v[16]!=0 {input.flags &= ~v[17];parent+=1}
  out,ok:=r.player_update_veto(input);if !ok {fail(k,1)}
  data_a:=0x12340000+u32(k);data_b:=0x56780000+u32(k);mask_a:=v[18];mask_b:=v[19]
  if v[16]!=0 {
   if mask_a==v[17] {data_a=0xffff_ffff;mask_a=0xffff_ffff} else if mask_b==v[17] {data_b=0xffff_ffff;mask_b=0xffff_ffff}
  }
  expected:=[12]u32{u32(out.veto),u32(out.saw_score),u32(out.score),u32(out.count),u32(out.exit),v[16],input.flags,v[16],data_a,mask_a,data_b,mask_b}
  for value,j in expected {if value!=u32le(b[80+j*4:]) {fail(k,80+j*4)}}
  if out.veto {vetoes+=1}
 }
 fmt.printf("cases=20480 mismatches=0 vetoes=%d continuous_parent=%d\n",vetoes,parent)
}
