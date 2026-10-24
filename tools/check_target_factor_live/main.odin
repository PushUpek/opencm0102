package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("target factor case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+int(u32le(raw[4:]))*1288||u32le(raw)!=0x32465441||(u32le(raw[4:])<1||u32le(raw[4:])>32)||u32le(raw[8:])!=1288 {os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))}
 draws,clamped:=0,0
 for k in 0..<int(u32le(raw[4:])) {b:=raw[12+k*1288:];if u32le(b)!=u32(k) {fail(k,"id")};input:g.Action_Target_Factor_Input;copy(input.source[:],b[8:454]);copy(input.candidate[:],b[454:900]);input.source_token=u32le(b[1284:]);input.x=i8(b[900]);input.y=i8(b[901]);input.phase=i8(b[902]);input.match_byte=b[903];input.flags=u32le(b[904:]);input.team_flags=u32le(b[912:]);input.tactic=u16(u32le(b[916:]));input.random=state(b[920:]);input.precision=r.Precision(u32le(b[4:]));out,ok:=g.action_target_factor(input,table[:]);if !ok {fail(k,"domain")}
 if out.factor!=u32le(b[944:]) {fmt.eprintf("model=%x native=%x\n",out.factor,u32le(b[944:]));fail(k,"factor")};if out.distance!=u32le(b[948:])||u32le(b[952:])!=1||out.flags_calls!=u32le(b[956:])||out.random!=state(b[932:]) {fail(k,"distance/helpers/state")}
 if out.draws.count!=u32le(b[1280:]) {fail(k,"draw count")}
 for j in 0..<8 {d:=out.draws.records[j];a:=b[960+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]) {fail(k,"ordered RNG")}}
 draws+=int(out.draws.count);clamped+=int(out.factor==0x3d4ccccd)
 };fmt.printf("cases=%d RNG=%d clamped=%d mismatches=0\n",int(u32le(raw[4:])),draws,clamped)
}
