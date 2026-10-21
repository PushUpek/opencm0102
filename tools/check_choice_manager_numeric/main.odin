package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64 {return u64(u32le(b))|u64(u32le(b[4:]))<<32}
fixed :: proc(b:[]u8,scale:int)->(v:i128,ok:bool) {
 m:=u64le(b);e:=int(u16(b[8])|u16(b[9]&127)<<8);if e==0x7fff {return 0,false};if m==0 {return 0,true};shift:=e-16383-63+scale
 if shift>=0 {if shift>63 {return 0,false};v=i128(m)<<uint(shift)}else{right:= -shift;if right>=64 || m&((u64(1)<<uint(right))-1)!=0 {return 0,false};v=i128(m>>uint(right))}
 if b[9]&128!=0 {v= -v};return v,true
}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+12288*22 || u32le(raw)!=0x314d434e || u32le(raw[4:])!=12288 || u32le(raw[8:])!=22 {os.exit(2)};defer delete(raw)
 for k in 0..<12288 {
  b:=raw[12+k*22:];out,ok:=n.choice_manager_value(u32le(b[4:]),n.Precision(u32le(b)));value,valid:=fixed(b[12:22],80)
  if !ok || !valid || out.score!=i32(u32le(b[8:])) || out.raw!=value {fmt.eprintf("manager numeric mismatch case=%d got=%v\n",k,out);os.exit(3)}
 }
 fmt.println("cases=12288 raw_and_integer_comparisons=24576 mismatches=0")
}
