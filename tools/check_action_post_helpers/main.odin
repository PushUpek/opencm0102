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
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+24576*2280{os.exit(2)};defer delete(raw)
 if u32le(raw)!=0x31485041||u32le(raw[4:])!=24576||u32le(raw[8:])!=2280{os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4{os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table{v=i32(u32le(tb[j*4:]))}
 draws,returns,directions,roles:=0,0,0,0
 for k in 0..<24576 {
  row:=raw[12+k*2280:];v:[44]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k){fail(k,"ID")}
  source:u32=0x20004796;target:u32=0x20006a6e;if v[3]!=0{target=source};if v[4]==0{target=0}
  i:=g.Action_Post_Route_Input{tokens={source,target},winner_score=i16(v[5]),command=i8(v[6]),bp=v[7],flag1c=u8(v[8]),flag2c=u8(v[9]),argument=u8(v[10]),counters={u8(v[11]),u8(v[11]>>8)},match_side=u8(v[12]),phase=i8(v[13]),commentary_context=0x1234,staff5d=i8(k/3),random=state(row[68:]),precision=r.Precision(v[1])};copy(i.players[0][:],row[176:622]);copy(i.players[1][:],row[622:1068]);
  c:=g.Action_Post_Helpers_Context{direction={match_present=v[2]!=0},mode=u8(v[14]),target_increment=u8(v[15])};for side in 0..<2{for &t in c.tactics[side]{t=u16(v[16])}}
  o,ok:=g.action_post_helpers(i,c,table[:]);if !ok{fail(k,"domain")};p:=&o.route
  rc:u32;if o.role_called{rc=o.role&0x30!=0?2:1}
  if p.boundary!=v[23]||u32(o.direction_called)!=v[24]||rc!=v[25]||(o.role_called&&u32(o.role)!=v[26])||u32(p.returned)!=v[27]||p.argc!=v[28]||(p.argc!=0&&p.context_token!=v[29])||p.frame30!=v[31]||p.bp!=v[32]||u32(p.counters[0])|u32(p.counters[1])<<8!=v[33]||u32(p.match_side)!=v[34]||p.random!=state(row[80:])||p.draws.count!=v[36]{fmt.eprintln(k,p.boundary,v[23],p.frame30,v[31],p.bp,v[32],p.draws.count,v[36]);fail(k,"result/state")}
  if p.field14_cleared&&v[30]!=0{fail(k,"field14")}
  if o.direction_called&&v[35]&255!=0{fail(k,"direction output")}
  if p.boundary==0x6e996e&&i32(o.direction.balance)!=i32(v[29]){fail(k,"direction balance")}
  for j in 0..<int(p.argc){if p.args[j]&p.arg_masks[j]!=v[37+j]&p.arg_masks[j]{fail(k,"prepared arguments")}}
  for side in 0..<2{for b,j in p.players[side]{if b!=row[1068+side*446+j]{fmt.eprintln("player",side,j,b,row[1068+side*446+j]);fail(k,"player bytes")}}}
  for j in 0..<int(p.draws.count){d:=p.draws.records[j];a:=row[1960+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||u32le(a[36:])!=0{fail(k,"ordered RNG")}}
  for j in int(p.draws.count)..<8{for b in row[1960+j*40:1960+(j+1)*40]{if b!=0{fail(k,"unused RNG")}}}
  draws+=int(p.draws.count);returns+=int(p.returned);directions+=int(o.direction_called);roles+=int(o.role_called)
 }
 fmt.printf("cases=24576 RNG=%d caller_returns=%d direction_calls=%d role_paths=%d mismatches=0\n",draws,returns,directions,roles)
}
