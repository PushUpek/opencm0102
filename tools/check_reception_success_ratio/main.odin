package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 count :: 256*256*3
 if len(raw)!=12+count*16||u32le(raw)!=0x31524352||u32le(raw[4:])!=count||u32le(raw[8:])!=16{os.exit(2)}
 for k in 0..<count{
  row:=raw[12+k*16:]
  value,valid:=n.reception_success_ratio(u8(u32le(row[4:])),u8(u32le(row[8:])),n.Precision(u32le(row)))
  if !valid||value!=u32le(row[12:]){fmt.eprintln("reception ratio mismatch",k,value);os.exit(3)}
 }
 fmt.printf("cases=%d mismatches=0\n",count)
}
