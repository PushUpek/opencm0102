package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+1024*496||u32le(raw)!=0x31484949||u32le(raw[4:])!=1024||u32le(raw[8:])!=496 {os.exit(2)}
 for k in 0..<1024 {
  b:=raw[12+k*496:];input:r.Injury_History;input.head=i32(u32le(b[8:]));input.tail=i32(u32le(b[12:]));input.length=int(u32le(b[16:]));copy(input.bytes[:],b[80:288])
  payload:[48]u8;copy(payload[:],b[32:80]);out,ok:=r.injury_history_add(input,payload)
  if !ok||u32le(b)!=u32(k)||out.head!=i32(u32le(b[20:]))||out.tail!=i32(u32le(b[24:]))||out.length!=int(u32le(b[28:])) {fmt.eprintf("history metadata %d\n",k);os.exit(3)}
  for j in 0..<208 {if out.bytes[j]!=b[288+j] {fmt.eprintf("history file %d byte %d\n",k,j);os.exit(3)}}
 }
 fmt.println("cases=1024 history metadata/file mismatches=0")
}
