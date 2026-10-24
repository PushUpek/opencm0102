package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u16le :: proc(b:[]u8)->u16{return u16(b[0])|u16(b[1])<<8}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintln("direction-live",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12{os.exit(2)};defer delete(raw)
 count:=int(u32le(raw[4:]));if u32le(raw)!=0x314c4446||u32le(raw[8:])!=133874||count<=0||count>32||len(raw)!=12+count*133874{os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table{v=i32(u32le(tb[j*4:]))}
 draws,suffix,phase:=0,0,0
 for k in 0..<count{
  b:=raw[12+k*133874:];v:[40]u32;for &x,j in v{x=u32le(b[j*4:])};m:=b[1944:1944+65536];ref:=b[133126:133190];staff:=b[133016:133126]
  i:=g.Action_Direction_Complete_Input{tokens={v[5],v[6]},outputs={u8(v[12]),u8(v[13]),u8(v[14])},argument4=i8(v[8]),staff5c=i8(staff[0x5c]),staff5d=i8(staff[0x5d]),referee25=i8(ref[0x25]),referee27=i8(ref[0x27]),match_penalty={i8(m[0x1ad]),i8(m[0x1ae])},team_counter={m[0xf5c9],m[0xf5ff]},human_context=v[30]!=0,fixture_club=v[32]!=0,club_token=v[32],context_club=v[31],club_id=i32(v[33]),club_count=i32(v[34])}
  copy(i.players[0][:],b[160:606]);copy(i.players[1][:],b[606:1052]);for side in 0..<2{for &x,j in i.tactics[side]{x=u16le(b[133190+side*22+j*2:])}}
  i.prefix={match_present=v[3]!=0,referee_present=v[28]&2!=0,referee24=i8(ref[0x24]),referee28=i8(ref[0x28]),balance=i16(v[19]),command=i8(v[7]),clock=i16(u16le(m[0x8ed0:])),phase_player_side=i8(v[27]),carrier_present=v[28]&1!=0,carrier_side=i8(v[29]),ball_y=i8(m[0x8ea8]),random=state(b[84:]),precision=r.Precision(v[1])};copy(i.prefix.phase[:],m[0x475a:0x476a])
  o,ok:=g.action_direction_complete(i,table[:]);if !ok{fmt.eprintln(i.prefix,i.staff5c,i.referee27);fail(k,"domain")}
  if v[0]!=u32(k)||o.value!=u8(v[18])||o.outputs[0]!=u8(v[15])||o.outputs[1]!=u8(v[16])||o.outputs[2]!=u8(v[17])||o.prefix.balance!=i16(v[20])||o.random!=state(b[96:])||o.draws.count!=v[35]{fmt.eprintln(o.value,o.outputs,o.prefix.balance,o.random,o.draws.count,v[15:27]);fail(k,"return/outputs/state")}
  if v[38]!=v[39]||(v[36]~v[37])&0x3800!=0{fail(k,"CW/TOP")}
  expected:[65536]u8;copy(expected[:],m)
  for side in 0..<2{for x,j in o.players[side]{if x!=b[1052+side*446+j]{fail(k,"player")}};if v[5+side]>=v[4]&&u64(v[5+side])+446<=u64(v[4])+65536{offset:=int(v[5+side]-v[4]);copy(expected[offset:offset+446],o.players[side][:])}}
  copy(expected[0x475a:0x476a],o.prefix.phase[:]);if v[2]>=v[4]&&u64(v[2])+0xf5bc<=u64(v[4])+65536{at:=int(v[2]-v[4])+0xf5ba;expected[at]=u8(o.prefix.balance);expected[at+1]=u8(u16(o.prefix.balance)>>8)}
  for x,j in expected{if x!=b[67480+j]{fmt.eprintln("match offset",j,x,b[67480+j]);fail(k,"match footprint")}}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=b[133234+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]){fmt.eprintln(j,d);fail(k,"ordered RNG")}}
  draws+=int(o.draws.count);suffix+=int(o.suffix_called);phase+=int(o.prefix.phase_reset)
 }
 fmt.printf("cases=%d suffix=%d phase_resets=%d RNG=%d mismatches=0\n",count,suffix,phase,draws)
}
