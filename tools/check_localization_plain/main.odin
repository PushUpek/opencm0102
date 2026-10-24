package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+96*1100||u32le(raw)!=0x31504c43||u32le(raw[4:])!=96||u32le(raw[8:])!=1100 {os.exit(2)}
 for k in 0..<96 {b:=raw[12+k*1100:];n:=0;for n<64&&b[12+n]!=0 {n+=1};if n==64||u32le(b)!=u32(k)||u32le(b[8:])!=(k>=48?0:0xffff_ffff) {os.exit(3)}
  out,ok:=r.localization_plain_3013(u32le(b[4:]),b[12:12+n]);if !ok {os.exit(3)};for byte,j in out {if byte!=b[76+j] {fmt.eprintf("localization case=%d byte=%d model=%x native=%x\n",k,j,byte,b[76+j]);os.exit(3)}}
 };fmt.println("cases=96 mismatches=0; full 1024-byte buffers, English fallback")
}
