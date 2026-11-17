package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u16le :: proc(b:[]u8)->u16{return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32{return u32(u16le(b))|u32(u16le(b[2:]))<<16}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)<12||u32le(b)!=0x31544643||u32le(b[8:])!=240{os.exit(2)}
 count:=int(u32le(b[4:]));if len(b)!=12+count*240{os.exit(2)}
 for j in 0..<count{
  row:=b[12+j*240:][:240]
  input:=g.Coach_Formation_Template_Input{precision=.Bits_53,denominator=transmute(i32)u32le(row[224:]),style=u8(u32le(row[228:]))}
  for k in 0..<11{input.primary[k]=u16le(row[k*2:]);input.secondary[k]=u16le(row[22+k*2:])}
  for k in 0..<35{input.ratings[k/5][k%5]=transmute(i32)u32le(row[44+k*4:])}
  copy(input.statistics[:],row[184:224])
  result,ok:=g.coach_formation_template(input);wanted:=u64le(row[232:])
  if !ok||result!=wanted{fmt.eprintf("formation template case=%d result=%016X wanted=%016X valid=%v\n",j,result,wanted,ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_formation_template=true mismatches=0\n",count)
}
