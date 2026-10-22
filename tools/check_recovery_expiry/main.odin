package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+12288*186||u32le(raw)!=0x31584552||u32le(raw[4:])!=12288||u32le(raw[8:])!=186 {os.exit(2)}
 for k in 0..<12288 {
  b:=raw[12+k*186:];input:r.Recovery_Expiry_Input
  input.id=i32(u32le(b[4:]));input.record_count=i32(u32le(b[8:]));input.injury_count=3;input.flag=u32le(b[16:]);input.club_present=u32le(b[20:])!=0
  copy(input.row[:],b[28:59]);copy(input.injury[:],b[90:138])
  row,injury,ok:=r.recovery_expiry_silent(input)
  if !ok||u32le(b)!=u32(k) {fmt.eprintf("expiry domain %d\n",k);os.exit(3)}
  for j in 0..<31 {if row[j]!=b[59+j] {fmt.eprintf("expiry row %d\n",k);os.exit(3)}}
  for j in 0..<48 {if injury[j]!=b[138+j] {fmt.eprintf("expiry injury %d\n",k);os.exit(3)}}
 }
 input:r.Recovery_Expiry_Input;input.id=0;input.record_count=1;input.injury_count=1
 _,_,ok:=r.recovery_expiry_silent(input);if ok {os.exit(3)}
 input.injury[0]=0x51;input.flag=1;input.club_present=true
 _,_,ok=r.recovery_expiry_silent(input);if ok {os.exit(3)}
 input.flag=0
 _,_,ok=r.recovery_expiry_silent(input);if !ok {os.exit(3)}
 fmt.println("cases=12288 full silent expiry mismatches=0")
}
