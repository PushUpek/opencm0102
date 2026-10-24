package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("flags case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12+832||u32le(raw)!=0x32475446||u32le(raw[8:])!=832 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if count<1||count>32||len(raw)!=12+count*832 {os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))};draws:=0
 for k in 0..<count {b:=raw[12+k*832:];if u32le(b)!=u32(k) {fail(k,"id")};i:g.Action_Target_Flags_Input;copy(i.candidate[:],b[8:454]);i.cover=b[454];i.ahead=b[455];i.flag=b[456];i.keeper_present=b[457]!=0;i.keeper_y=i8(b[458]);i.role=u16(u32le(b[460:]));i.random=state(b[464:]);i.precision=r.Precision(u32le(b[4:]));out,ok:=g.action_target_flags(i,table[:]);if !ok {fail(k,"domain")}
 if u32(out.flag)!=u32le(b[488:])||out.wide_calls!=u32le(b[492:])||out.deep_calls!=u32le(b[496:])||out.random!=state(b[476:])||out.draws.count!=u32le(b[820:]) {fail(k,"flag/helpers/state")}
 for j in 0..<8 {d:=out.draws.records[j];a:=b[500+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]) {fail(k,"ordered RNG")}}
 draws+=int(out.draws.count)
 };fmt.printf("cases=%d RNG=%d mismatches=0\n",count,draws)
}
