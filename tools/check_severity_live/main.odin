package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
main :: proc(){if len(os.args)!=3{os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12{os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if u32le(raw)!=0x324c5653||u32le(raw[8:])!=484||count<=0||count>32||len(raw)!=12+count*484{os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table{v=i32(u32le(tb[j*4:]))};draws:=0
 for k in 0..<count{b:=raw[12+k*484:];out,ok:=g.action_severity_prefix(state(b[32:]),table[:],r.Precision(u32le(b[4:])));if !ok||u32le(b)!=u32(k)||out.random!=state(b[44:])||out.draw_count!=u32le(b[80:]){fmt.eprintln("state/count",k);os.exit(3)};for j in 0..<2{if i32(out.severity[j])!=i32(u32le(b[56+j*4:]))||i32(out.injury_kind[j])!=i32(u32le(b[64+j*4:]))||out.factor_bits[j]!=u32le(b[72+j*4:]){fmt.eprintln("locals",k);os.exit(3)}};for j in 0..<int(out.draw_count){d:=out.draws[j];a:=b[84+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]){fmt.eprintln("ordered RNG",k,j);os.exit(3)}};draws+=int(out.draw_count)
 };fmt.printf("cases=%d RNG=%d mismatches=0\n",count,draws)
}
