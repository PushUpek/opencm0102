package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+450*44 {os.exit(2)};if u32le(raw)!=0x31534843||u32le(raw[4:])!=450||u32le(raw[8:])!=44 {os.exit(2)}
 for k in 0..<450 {if selected>=0&&k!=selected {continue};b:=raw[12+k*44:];v:[11]u32;for j in 0..<11 {v[j]=u32le(b[j*4:])};out,ok:=r.crt_small_contract(v[1],v[2],v[3]);if !ok||v[0]!=u32(k)||v[1]!=u32(k/225+2) {os.exit(3)};values:=[7]u32{out.initial_class,out.final_class,out.success,out.preserved,out.reservations,out.threshold,out.freed};for word,j in values {if word!=v[4+j] {fmt.eprintf("small case=%d field=%d got=%d expected=%d\n",k,j,word,v[4+j]);os.exit(3)}}}
 fmt.println("cases=450 modes=2,3 mismatches=0")
}
