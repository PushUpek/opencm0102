package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u64le :: proc(b:[]u8)->u64{v:u64;for i in 0..<8{v|=u64(b[i])<<uint(i*8)};return v}
main :: proc(){
 if len(os.args)!=2{os.exit(2)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil||len(raw)!=12+8192*18{os.exit(2)};defer delete(raw)
 errors:=0
 for j in 0..<8192{
  row:=raw[12+j*18:];value,ok:=n.domestic_power_15(u64le(row),.Bits_53)
  raw_exp:=u16(row[16])|u16(row[17])<<8;exp:=int(raw_exp&0x7FFF)-16383-63
  wanted:=n.Shot_Binary{mantissa=u64le(row[8:]),exponent=exp,negative=raw_exp&0x8000!=0}
  if !ok||n.sb_compare(value,wanted)!=0{if errors<8{fmt.eprintln(j,u64le(row),value,wanted)};errors+=1}
 }
 if errors!=0{fmt.eprintln("domestic power mismatches",errors);os.exit(3)}
 fmt.println("cases=8192 domestic_power=true mismatches=0")
}
