package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<8 || u32le(raw)!=0x32535250 {os.exit(2)};defer delete(raw)
 count:=int(u32le(raw[4:]));if len(raw)!=8+count*7013 {os.exit(2)}
 copied:=0
 for index in 0..<count {
  b:=raw[8+index*7013:];input:g.Pressure_Input;input.precision=n.Precision(u32le(b))
  for i in 0..<12 {copy(input.players[i][:],b[4+i*446:4+(i+1)*446])}
  for side in 0..<2 {for slot in 0..<11 {input.tactics[side][slot]=u16le(b[5356+(side*11+slot)*2:])};copy(input.roles[side][:],b[5400+side*128:5528+side*128])}
  input.count=i8(b[5656]);input.list_present=b[5657]!=0;input.existing_count=u16(b[5658]);copy(input.candidates[:],b[5659:5670])
  result,ok:=g.pressure(input)
  mismatch:=!ok || result.count!=i8(b[5670]) || result.sum!=i16(u16le(b[5671:])) || result.list_count!=u16le(b[5673:])
  for k in 0..<3 {
   payload:[446]u8
   if input.existing_count!=0 && k==0 {payload=input.players[11]} else if k-int(input.existing_count)>=0 && k-int(input.existing_count)<int(result.appended_count) {payload=result.payloads[k-int(input.existing_count)]}
   for value,j in payload {if value!=b[5675+k*446+j] {mismatch=true;break}}
  }
  if mismatch {fmt.eprintf("pressure mismatch case=%d precision=%d got=%v/%v/%v expected=%v/%v/%v\n",index,input.precision,result.count,result.sum,result.list_count,i8(b[5670]),i16(u16le(b[5671:])),u16le(b[5673:]));os.exit(3)}
  copied+=int(result.list_count)
 }
 // PC64 keeps the binary64 1.7 product below 17; PC53 rounds it to 17.
 a,_:=n.truncated_pressure_ratio(10,1,.Bits_53);b,_:=n.truncated_pressure_ratio(10,1,.Bits_64)
 if a!=17 || b!=16 {os.exit(4)}
 // Domain policy, separate from comparisons with original valid inputs.
 base:g.Pressure_Input;base.precision=.Bits_53
 for scenario in 0..<6 {
  bad:=base
  switch scenario {
  case 0:bad.subject_index=40
  case 1:bad.count=12
  case 2:bad.players[0][0x101]=5
  case 3:bad.players[0][0x101]=1;bad.players[0][0x1ae]=41
  case 4:bad.list_present=true;bad.existing_count=32766
  case 5:bad.precision=n.Precision(25)
  }
  result,ok:=g.pressure(bad)
  if ok || result!=(g.Pressure_Result{}) {os.exit(4)}
 }
 fmt.printf("cases=%d scalar_comparisons=%d payload_bytes=%d mismatches=0 copied_payloads=%d\n",count,count*3,count*3*446,copied)
}
