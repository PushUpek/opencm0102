package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("score case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12||u32le(raw)!=0x324c4354||u32le(raw[8:])!=842 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if (count<1||count>32)||len(raw)!=12+count*842 {os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))};draws,skips:=0,0
 for k in 0..<count {b:=raw[12+k*842:];if u32le(b)!=u32(k) {fail(k,"id")};i:g.Action_Target_Classify_Input;copy(i.candidate[:],b[8:454]);i.base_score=i32(u32le(b[454:]));i.context_action=b[458];i.side=b[459];i.first_command=b[460];i.second_command=b[461];i.fallback_command=b[462];i.bonus_command=i8(b[463]);i.flag=b[464];i.match_state=b[465];i.staff5c=i8(b[466]);i.role=u16(b[468])|u16(b[469])<<8;i.distance_bits=u32le(b[470:]);i.random=state(b[474:]);i.precision=r.Precision(u32le(b[4:]));out,ok:=g.action_target_classify(i,table[:]);if !ok {fail(k,"domain")}
 if out.score!=i32(u32le(b[498:]))||u32(out.command)!=u32le(b[502:])||u32(out.skipped)!=u32le(b[506:])||out.box_calls!=u32le(b[510:])||out.role_calls!=u32le(b[514:])||out.random!=state(b[486:])||out.draws.count!=u32le(b[838:]) {fmt.eprintln(out);fail(k,"classification/helpers/state")}
 for j in 0..<8 {d:=out.draws.records[j];a:=b[518+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]) {fail(k,"ordered RNG")}}
 draws+=int(out.draws.count);skips+=int(out.skipped)
 };fmt.printf("cases=%d RNG=%d skips=%d mismatches=0\n",count,draws,skips)
}
