package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc(){
 if len(os.args)!=2{os.exit(2)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil||len(raw)!=12+8192*42||u32le(raw)!=0x31465244{os.exit(2)};defer delete(raw)
 errors:=0
 for j in 0..<8192{
  row:=raw[12+j*42:]
  value,ok:=n.domestic_rank_factor(u64le(row[24:]),i16(u32le(row)),i16(u32le(row[4:])),i16(u32le(row[8:])),u8(u32le(row[12:])),i8(u32le(row[16:])),u32le(row[20:]))
  exp:=u16(row[40])|u16(row[41])<<8
  wanted:=n.Shot_Binary{mantissa=u64le(row[32:]),exponent=int(exp&0x7FFF)-16383-63,negative=exp&0x8000!=0}
  if !ok||n.sb_compare(value,wanted)!=0{if errors<10{fmt.eprintln("rank mismatch",j,ok,value,wanted)};errors+=1}
 }
 if errors!=0{fmt.eprintln("rank differences",errors);os.exit(3)}
 fmt.println("cases=8192 domestic_rank_factor=true mismatches=0")
}
