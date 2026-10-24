package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("target gate case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12+68||u32le(raw)!=0x31475441||u32le(raw[8:])!=68 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if count<1||count>73728||len(raw)!=12+count*68 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))}
 accepted,zero:=0,0
 for k in 0..<count {b:=raw[12+k*68:];if u32le(b)!=u32(k) {fail(k,"id")};i:=g.Action_Target_Gate_Input{factor=u32le(b[8:]),distance=u32le(b[12:]),base=i32(u32le(b[16:])),attribute10a=i8(u32le(b[20:])),attribute10d=i8(u32le(b[24:])),random=state(b[28:]),precision=r.Precision(u32le(b[4:]))};out,ok:=g.action_target_gate(i,table[:]);if !ok {fail(k,"domain")}
 if out.threshold!=u32le(b[52:])||out.bound!=i32(u32le(b[56:]))||out.result!=i32(u32le(b[60:]))||u32(out.accepted)!=u32le(b[64:])||out.random!=state(b[40:]) {fmt.eprintf("model threshold=%x bound=%d result=%d accepted=%v\n",out.threshold,out.bound,out.result,out.accepted);fail(k,"gate/state")}
 accepted+=int(out.accepted);zero+=int(out.bound==0)
 };fmt.printf("cases=%d accepted=%d rejected=%d zero_bounds=%d mismatches=0\n",count,accepted,count-accepted,zero)
}
