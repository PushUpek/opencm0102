package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
import date "../../src/legacy/date"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u16le :: proc(b:[]u8)->u16{return u16(b[0])|u16(b[1])<<8}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,what:string){fmt.eprintln("actor",k,what);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+12288*2362||u32le(raw)!=0x31544341||u32le(raw[4:])!=12288||u32le(raw[8:])!=2362{os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))};total,yes,queries,flags:=0,0,0,0
 miss_rejections:=0
 engine_table=table
 for k in 0..<12288{
  b:=raw[12+k*2362:];v:[24]u32;for &x,j in v{x=u32le(b[j*4:])};rows:[64][23]u8;for &row,j in rows{copy(row[:],b[554+j*23:554+(j+1)*23])}
  i:=g.Commentary_Actor_Input{code=i16(v[2]),marked=v[3],clock=i16(v[4]),staff_present=v[5]!=0,staff_id=i32(v[6]),staff_count=i32(v[7]),parent_id=i32(v[8]),assist_self=v[9]!=0,assist_present=v[10]!=0,role=u16(v[11]),info11=i8(v[12]),random=state(b[52:]),precision=r.Precision(v[1]),staff_date=date.Raw_Date{day=i16(u16le(b[550:])),year=u16le(b[552:])},registry=rows[:]};copy(i.player[:],b[96:542]);copy(i.current[:],b[542:550]);o,ok:=g.commentary_actor(i,table[:]);if !ok{fail(k,"domain")}
  if v[0]!=u32(k)||u32(o.value)!=v[19]||(o.flag_written?u32(1):v[23])!=v[20]||o.random!=state(b[64:])||o.draws.count!=v[21]||o.queries!=v[22]{fmt.eprintln(i.code,o.value,v[19],o.queries,v[22],o.random,state(b[64:]));fail(k,"return/state/query")}
  check_actor_engine(k,i,b)
  if (i.code==0x219E||i.code==0x21B1||i.code==0x21B2)&&g.commentary_miss_reject(i.player,i.clock) {
   if v[19]!=0||v[21]!=0||v[22]!=0||state(b[64:])!=i.random{fail(k,"miss rejection")}
   miss_rejections+=1
  }
  for x,j in o.date30{if x!=b[2346+j]{fmt.eprintln(o.date30,b[2346:2354]);fail(k,"date scratch")}}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=b[2026+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fail(k,"ordered RNG")}}
  total+=int(o.draws.count);yes+=int(o.value);queries+=int(o.queries);flags+=int(o.flag_written)
 }
 fmt.printf("cases=12288 accepted=%d flags=%d queries=%d RNG=%d mismatches=0\n",yes,flags,queries,total)
 fmt.printf("miss_rejections=%d mismatches=0\n",miss_rejections)
 fmt.printf("actor_engine_calls=%d query_boundaries=%d scan_boundaries=%d mismatches=0\n",actor_engine_calls,actor_engine_queries,actor_engine_scans)
}
