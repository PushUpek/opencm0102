package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<8 || u32le(raw)!=0x31524353 {os.exit(2)};defer delete(raw)
 count:=int(u32le(raw[4:]));if len(raw)!=8+count*18 {os.exit(2)}
 for n in 0..<count {
  b:=raw[8+n*18:];input:=g.Score_Context_Input{b[0],b[1],b[2],b[3],b[4],b[5],i16(u16le(b[6:])),u16le(b[8:]),i16(u16le(b[10:]))}
  result:=g.score_context(input)
  for value,i in result.values {if value!=b[12+i] {fmt.eprintf("score-context mismatch case=%d field=%d got=%d expected=%d\n",n,i,value,b[12+i]);os.exit(3)}}
  if result.returned!=b[17] {fmt.eprintf("score-context mismatch case=%d return\n",n);os.exit(3)}
 }
 fmt.printf("cases=%d comparisons=%d mismatches=0\n",count,count*6)
}
