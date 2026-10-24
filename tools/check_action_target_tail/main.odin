package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("score case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12||u32le(raw)!=0x314c5454||u32le(raw[8:])!=1854 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if count!=24576||len(raw)!=12+count*1854 {os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))};draws,eligible,changes:=0,0,0
 for k in 0..<count {b:=raw[12+k*1854:];if u32le(b)!=u32(k) {fail(k,"id")};i:g.Action_Target_Tail_Input;c:=&i.classify;copy(c.candidate[:],b[8:454]);c.base_score=i32(u32le(b[454:]));c.context_action=b[458];c.side=b[459];c.first_command=b[460];c.second_command=b[461];c.fallback_command=b[462];c.bonus_command=i8(b[463]);c.flag=b[464];c.match_state=b[465];c.staff5c=i8(b[466]);c.role=u16(b[468])|u16(b[469])<<8;c.distance_bits=u32le(b[470:]);c.random=state(b[474:]);c.precision=r.Precision(u32le(b[4:]));i.current={player=u32le(b[1802:]),score=i16(u16(u32le(b[1806:]))),command=u8(u32le(b[1810:]))};i.candidate_token=0x2000f000;f:=&i.final;f.match_state=i8(c.match_state);f.match_intensity=i8(u8(u32le(b[1818:])));f.role=c.role;f.carrier_present=u32le(b[1814:])!=0;f.carrier_self=u32le(b[1814:])==2;f.match_angle=i16(u16(u32le(b[1822:])));f.distance_bits=u32le(b[1826:]);out,ok:=g.action_target_tail(i,table[:]);if !ok {fail(k,"domain")}
 if out.score!=i16(u16(u32le(b[498:])))||out.winner.player!=u32le(b[1830:])||i32(out.winner.score)!=i32(u32le(b[1834:]))||u32(out.winner.command)!=u32le(b[1838:])||u32(out.final.output1)!=u32le(b[1842:])||u32(out.final.output2)!=u32le(b[1846:])||u32(out.eligible)!=u32le(b[1850:])||out.random!=state(b[486:]) {fmt.eprintln("case",k,out);fmt.eprintln("expected",b[1830:1854]);fail(k,"tail/winner/state")}
 index:=0
 traces:=[3]^r.Draw_Trace{&out.classify.draws,&out.final.draws,&out.draws}
 for trace in traces {for j in 0..<int(trace.count) {d:=trace.records[j];a:=b[518+index*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]) {fmt.eprintln(d);fail(k,"ordered RNG")};index+=1}}
 if u32(index)!=u32le(b[1798:]) {fail(k,"RNG count")}
 draws+=index;eligible+=int(out.eligible);changes+=int(out.changed)
 };fmt.printf("cases=%d RNG=%d eligible=%d changes=%d mismatches=0\n",count,draws,eligible,changes)
}
