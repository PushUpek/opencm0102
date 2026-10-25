package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(p:[]u8)->u32{return u32(p[0])|u32(p[1])<<8|u32(p[2])<<16|u32(p[3])<<24}
state :: proc(p:[]u8)->r.State{return {crt=u32le(p),index=int(u32le(p[4:])),bias=u32le(p[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("post-helpers case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+3072*133728{os.exit(2)};defer delete(raw)
 if u32le(raw)!=0x31464841||u32le(raw[4:])!=3072||u32le(raw[8:])!=133728{os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4{os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table{v=i32(u32le(tb[j*4:]))}
 draws,returns,directions,roles:=0,0,0,0
 for k in 0..<3072 {
  row:=raw[12+k*133728:];v:[50]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k){fail(k,"ID")}
  source:u32=0x20004796;target:u32=0x20006a6e;if v[3]!=0{target=source};if v[4]==0{target=0}
  i:=g.Action_Post_Route_Input{tokens={source,target},winner_score=i16(v[5]),command=i8(v[6]),bp=v[7],flag1c=u8(v[8]),flag2c=u8(v[9]),argument=u8(v[10]),counters={u8(v[11]),u8(v[11]>>8)},match_side=u8(v[12]),phase=i8(v[13]),commentary_context=0x1234,staff5d=i8(k/3),random=state(row[68:]),precision=r.Precision(v[1])};copy(i.players[0][:],row[200:646]);copy(i.players[1][:],row[646:1092]);
  c:=g.Action_Post_Direction_Context{direction={match_present=v[2]!=0},mode=u8(v[14]),target_increment=u8(v[15]),full={staff5c=0,staff5d=i.staff5d},frame28=0xa5,roster_base=0x20004796};for side in 0..<2{for &t in c.tactics[side]{t=u16(v[16])}}
  c.roster[0]=i.players[0];if v[3]==0{c.roster[20]=i.players[1]}
  initial:[65536]u8;copy(initial[:],row[2624:68160]);o,ok:=g.action_post_follow_helpers(i,c,initial,0x20000000,table[:]);if !ok{fail(k,"follow domain")};defer delete(o.draws)
  p:=&o.previous.route;follow:=row[133696:133728]
  if o.boundary!=v[23]||o.random!=state(row[80:])||len(o.draws)!=int(v[36])||u32(o.carrier_called)!=u32le(follow[4:])||u32(o.apply_called)!=u32le(follow[8:])||u32(o.phase_called)!=u32le(follow[12:]){fmt.eprintln(k,"boundary",o.boundary,v[23],"RNG",len(o.draws),v[36],"helpers",o.carrier_called,o.apply_called,o.phase_called,"native",u32le(follow[4:]),u32le(follow[8:]),u32le(follow[12:]));fail(k,"boundary/state/helpers")}
  for x,j in o.match{if x!=row[68160+j]{fmt.eprintln(k,"world offset",j,x,row[68160+j],"boundary",o.boundary,"helpers",o.carrier_called,o.apply_called,o.phase_called);fail(k,"whole world")}}
  if o.apply_called&&(u32(o.flag)!=u32le(follow[16:])||o.float_bits!=u32le(follow[20:])){fail(k,"apply outputs")}
  for d,j in o.draws{a:=row[1984+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fmt.eprintln(k,j,d);fail(k,"ordered RNG")}}
  draws+=len(o.draws);returns+=int(p.returned);directions+=int(o.carrier_called);roles+=int(o.apply_called)+int(o.phase_called)
 }
 fmt.printf("cases=3072 returns=%d carrier=%d apply_or_phase=%d RNG=%d mismatches=0\n",returns,directions,roles,draws)
}
