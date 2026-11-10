package main
import "core:fmt"
import "core:os"
import "core:math/bits"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31485350||u32le(raw[8:])!=72{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*72{os.exit(2)}
 precisions:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*72:];if u32le(row)>2{os.exit(2)}
  input:=r.Player_History_Input{player_id=i32(u32le(row[4:])),player_count=i32(u32le(row[8:])),kind=u8(u32le(row[12:])),field=u8(u32le(row[16:])),row_present=u32le(row[20:])!=0,fallback_bits=u32le(row[24:]),precision=precisions[u32le(row)]}
  copy(input.row[:],row[28:60]);value,ok:=r.player_history(input)
  mantissa:u64;exponent:u16
  if value.mantissa!=0{width:=64-int(bits.leading_zeros(value.mantissa));mantissa=value.mantissa<<uint(64-width);exponent=u16(value.exponent+width-1+16383);if value.negative{exponent|=0x8000}}
  wanted_mantissa:=u64le(row[60:]);wanted_exponent:=u16(row[68])|u16(row[69])<<8
  if !ok||mantissa!=wanted_mantissa||exponent!=wanted_exponent{fmt.eprintf("player history mismatch case=%d pc=%d kind=%d field=%d got=%x:%x expected=%x:%x\n",k,u32le(row),input.kind,input.field,exponent,mantissa,wanted_exponent,wanted_mantissa);os.exit(3)}
 }
 fmt.printf("cases=%d player_history=true exact80=true mismatches=0\n",count)
}
