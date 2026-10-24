package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("score case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12||u32le(raw)!=0x32534354||u32le(raw[8:])!=1280 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if (count<1||count>32)||len(raw)!=12+count*1280 {os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))};draws:=0
 for k in 0..<count {b:=raw[12+k*1280:];if u32le(b)!=u32(k) {fail(k,"id")};i:g.Action_Target_Score_Input;copy(i.candidate[:],b[8:454]);copy(i.source[:],b[454:900]);i.source_present=b[900]!=0;i.source_matches=b[901]!=0;i.flag=b[902];i.command=i8(b[903]);i.relation=i16(u16(b[904])|u16(b[905])<<8);i.random=state(b[908:]);i.precision=r.Precision(u32le(b[4:]));out,ok:=g.action_target_score(i,table[:]);if !ok {fail(k,"domain")}
 if out.factor!=i32(u32le(b[932:]))||out.score!=i32(u32le(b[936:]))||u32(u8(out.command))!=u32le(b[940:])||out.factor_calls!=u32le(b[944:])||out.zone_calls!=u32le(b[948:])||out.relation_calls!=u32le(b[952:])||out.random!=state(b[920:])||out.draws.count!=u32le(b[1276:]) {fmt.eprintln(out);fail(k,"score/helpers/state")}
 for j in 0..<8 {d:=out.draws.records[j];a:=b[956+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]) {fail(k,"ordered RNG")}}
 draws+=int(out.draws.count)
 };fmt.printf("cases=%d RNG=%d mismatches=0\n",count,draws)
}
