package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(p:[]u8)->u32{return u32(p[0])|u32(p[1])<<8|u32(p[2])<<16|u32(p[3])<<24}
state :: proc(p:[]u8)->r.State{return {crt=u32le(p),index=int(u32le(p[4:])),bias=u32le(p[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("direction-prefix case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+24576*268{os.exit(2)};defer delete(raw)
 if u32le(raw)!=0x31504441||u32le(raw[4:])!=24576||u32le(raw[8:])!=268{os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4{os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table{v=i32(u32le(tb[j*4:]))}
 draws,returns,stops,resets:=0,0,0,0
 for k in 0..<24576 {
  row:=raw[12+k*268:];v:[37]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k){fail(k,"ID")}
  i:=g.Action_Direction_Prefix_Input{match_present=v[2]!=0,referee_present=v[3]!=0,command=i8(v[4]),clock=i16(v[5]),x=i8(v[6]),y=i8(v[7]),referee24=i8(v[8]),referee28=i8(v[9]),balance=i16(v[10]),phase_player_side=i8(v[11]),carrier_side=i8(v[12]),carrier_present=v[13]!=0,ball_y=i8(v[14]),random=state(row[60:]),precision=r.Precision(v[1])};copy(i.phase[:],row[72:88])
  o,ok:=g.action_direction_prefix(i,table[:]);if !ok{fail(k,"domain")}
  if o.boundary!=v[22]||i32(o.balance)!=i32(v[23])||(o.boundary!=0&&i32(o.minute)!=i32(v[24]))||o.random!=state(row[128:])||o.draws.count!=v[35]||v[36]!=0{fmt.eprintln(k,o,v[22:]);fail(k,"result/state")}
  for x,j in o.phase{if x!=row[100+j]{fail(k,"phase")}}
  if v[29]!=0xaabbccdd||v[30]!=0x11223300||v[31]!=0x55667788{fail(k,"output bytes")}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=row[148+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||u32le(a[36:])!=0{fail(k,"ordered RNG")}}
  for j in int(o.draws.count)..<3{for b in row[148+j*40:148+(j+1)*40]{if b!=0{fail(k,"unused RNG")}}}
  draws+=int(o.draws.count);returns+=int(o.boundary==0);stops+=int(o.boundary!=0);resets+=int(o.phase_reset)
 }
 fmt.printf("cases=24576 RNG=%d early_returns=%d bounded=%d phase_resets=%d mismatches=0\n",draws,returns,stops,resets)
}
