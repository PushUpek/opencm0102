package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)<12||u32le(b)!=0x31424643||u32le(b[8:])!=48{os.exit(2)}
 count:=int(u32le(b[4:]));if len(b)!=12+count*48{os.exit(2)}
 modes:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for j in 0..<count{
  row:=b[12+j*48:][:48];pc:=int(u32le(row[36:]));if pc>2{os.exit(2)}
  i:=n.Coach_Formation_Balance_Input{bias=u64le(row[16:]),sum=transmute(i32)u32le(row[24:]),denominator=transmute(i32)u32le(row[28:]),style=u8(u32le(row[32:])),precision=modes[pc]}
  for &value,k in i.counts{value=u32le(row[k*4:])}
  result,ok:=n.coach_formation_balance(i);wanted:=u64le(row[40:])
  if !ok||result!=wanted{fmt.eprintf("formation balance case=%d input=%v result=%016X wanted=%016X valid=%v\n",j,i,result,wanted,ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_formation_balance=true mismatches=0\n",count)
}
