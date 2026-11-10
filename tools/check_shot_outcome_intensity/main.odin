package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 count :: 256*32*3
 if len(raw)!=12+count*32||u32le(raw)!=0x314F4953||u32le(raw[4:])!=count||u32le(raw[8:])!=32{os.exit(2)}
 for k in 0..<count{
  row:=raw[12+k*32:]
  value,ok:=n.shot_outcome_intensity(i16(u32le(row[8:])),i16(u32le(row[12:])),i16(u32le(row[16:])),u32le(row[20:])!=0,u8(u32le(row[4:])),n.Precision(u32le(row)))
  if !ok||u32le(row[24:])+u32(value)!=u32le(row[28:]){fmt.eprintln("shot intensity mismatch",k,ok,value);os.exit(3)}
 }
 fmt.printf("cases=%d mismatches=0\n",count)
}
