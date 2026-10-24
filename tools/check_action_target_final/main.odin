package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("score case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12||u32le(raw)!=0x314e4654||u32le(raw[8:])!=820 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if count!=24576||len(raw)!=12+count*820 {os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))};draws,early:=0,0
 for k in 0..<count {b:=raw[12+k*820:];if u32le(b)!=u32(k) {fail(k,"id")};i:g.Action_Target_Final_Input;copy(i.candidate[:],b[8:454]);i.command=b[454];i.match_state=i8(b[455]);i.match_intensity=i8(b[456]);i.carrier_present=b[457]!=0;i.carrier_self=b[457]==2;i.role=u16(b[458])|u16(b[459])<<8;i.match_angle=i16(u16(b[460])|u16(b[461])<<8);i.distance_bits=u32le(b[462:]);i.random=state(b[466:]);i.precision=r.Precision(u32le(b[4:]));out,ok:=g.action_target_final(i,table[:]);if !ok {fail(k,"domain")}
 if out.score!=i16(u16(b[490])|u16(b[491])<<8)||out.command!=b[492]||out.output1!=b[493]||out.output2!=b[494]||out.random!=state(b[478:])||out.draws.count!=u32le(b[816:]) {fmt.eprintln(out);fmt.eprintln(b[490:496]);fail(k,"final/helpers/state")}
 for j in 0..<8 {d:=out.draws.records[j];a:=b[496+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]) {fail(k,"ordered RNG")}}
 draws+=int(out.draws.count);early+=int(out.score== -20)
 };fmt.printf("cases=%d RNG=%d score_minus20=%d mismatches=0\n",count,draws,early)
}
