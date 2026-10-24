package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
z :: proc(b:[]u8)->[]u8 {for v,j in b {if v==0 {return b[:j]}};os.exit(2)}
main :: proc(){if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+216*2140||u32le(raw)!=0x31474543||u32le(raw[4:])!=216||u32le(raw[8:])!=2140 {os.exit(2)};defer delete(raw)
 for k in 0..<216 {b:=raw[12+k*2140:];o,ok:=r.grammar_english(z(b[16:80]),string(z(b[80:88])),string(z(b[88:92])),i32(u32le(b[4:])));if !ok||u32le(b)!=u32(k)||u32(o.non_null)!=u32le(b[8:])||o.length!=u32le(b[12:]) {os.exit(3)};for value,j in o.text {if value!=b[92+j] {fmt.eprintf("grammar case=%d byte=%d\n",k,j);os.exit(3)}}};fmt.println("cases=216 mismatches=0 English/default grammar")}
