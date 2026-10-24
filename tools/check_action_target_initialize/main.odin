package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){if len(os.args)!=2{os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+24576*48||u32le(raw)!=0x31495441||u32le(raw[4:])!=24576||u32le(raw[8:])!=48{os.exit(2)};defer delete(raw);early:=0
 for k in 0..<24576 {b:=raw[12+k*48:];out,ok:=g.action_target_initialize({x=i8(b[8]),y=i8(b[9]),phase=i8(b[10]),source_present=b[11]!=0,source_token=u32le(b[16:]),source_side=b[12],fallback_side=b[13],caches={u32le(b[20:]),u32le(b[24:])},precision=r.Precision(u32le(b[4:]))});hit:=u32le(b[28:])!=0;if !ok||out.early_return==hit||u32le(b[44:])!=0xa5a5a500||(hit&&(u32(out.side)!=u32le(b[32:])||out.distance!=u32le(b[36:])||u32(out.bucket_offset)!=u32le(b[40:]))) {fmt.eprintln("case",k,out,ok,"native",b[:48]);os.exit(3)};early+=int(out.early_return)
 };fmt.printf("cases=24576 early_returns=%d RNG=0 mismatches=0\n",early)
}
