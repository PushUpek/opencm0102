package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+256*1804 {os.exit(2)};if u32le(raw)!=0x31545844||u32le(raw[4:])!=256||u32le(raw[8:])!=1804 {os.exit(2)}
 for k in 0..<256 {if selected>=0&&k!=selected {continue};b:=raw[12+k*1804:];n:=0;for n<256&&b[12+n]!=0 {n+=1};out,ok:=r.diagnostic_text(b[12:12+n],u32le(b[4:]));if !ok||u32le(b)!=u32(k)||out.length!=u32le(b[8:]) {os.exit(3)}
  fields:=[4][256]u8{out.drive,out.dir,out.name,out.extension};for f,j in fields {for byte,q in f {if byte!=b[268+j*256+q] {fmt.eprintf("diagnostic case=%d field=%d byte=%d\n",k,j,q);os.exit(3)}}};for byte,j in out.text {if byte!=b[1292+j] {fmt.eprintf("text case=%d byte=%d got=%x expected=%x\n",k,j,byte,b[1292+j]);os.exit(3)}}
 }
 fmt.println("cases=256 original_splitpath_and_sprintf mismatches=0")
}
