package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 count :: 65536*2*2*2
 if len(raw)!=12+count*28||u32le(raw)!=0x31435253||u32le(raw[4:])!=count||u32le(raw[8:])!=28{os.exit(2)}
 for k in 0..<count{
  row:=raw[12+k*28:]
  value,bound,needed:=n.shot_result_choice(i16(u32le(row)),i16(u32le(row[4:])),u32le(row[8:])!=0,i32(u32le(row[12:])))
  if u32(value)!=u32le(row[16:])||u32(bound)!=u32le(row[20:])||u32(needed)!=u32le(row[24:]){fmt.eprintln("shot choice mismatch",k,value,bound,needed,u32le(row[16:]));os.exit(3)}
 }
 fmt.printf("cases=%d mismatches=0\n",count)
}
