package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){if len(os.args)!=2{os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+4096*96||u32le(raw)!=0x31544954||u32le(raw[4:])!=4096||u32le(raw[8:])!=96 {os.exit(2)};defer delete(raw);visits,accepted,nulls:=0,0,0
for k in 0..<4096{b:=raw[12+k*96:];if u32le(b)!=u32(k){os.exit(3)};i:g.Action_Target_Iterator_Input;i.count=i8(b[4]);for j in 0..<11{i.present[j]=b[6+j]!=0;i.slot[j]=i8(b[17+j]);i.status[j]=i8(b[28+j])};out,ok:=g.action_target_iterator(i);if !ok||out.visits!=u32le(b[40:])||out.accepted!=u32le(b[44:])||u32(out.null_diagnostic)!=u32le(b[92:]){fmt.eprintln(k,out);os.exit(3)};for v,j in out.order{if u32(v)!=u32le(b[48+j*4:]){os.exit(3)}};visits+=int(out.visits);accepted+=int(out.accepted);nulls+=int(out.null_diagnostic)}
fmt.printf("cases=4096 visits=%d accepted=%d null_diagnostics=%d mismatches=0\n",visits,accepted,nulls)
}
