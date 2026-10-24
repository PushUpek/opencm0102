package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("commentary-replay case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<16||u32le(raw)!=0x31524d43||u32le(raw[4:])!=384||u32le(raw[8:])!=65860||u32le(raw[12:])!=40{os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 pos,total:=16,0
 for k in 0..<384{
  if pos+65860>len(raw){os.exit(2)};v:[14]u32;for &x,j in v{x=u32le(raw[pos+j*4:])};if v[0]!=u32(k){fail(k,"ID")};pos+=56
  input:=raw[pos:pos+65536];pos+=65536;i:=g.Commentary_Replay_Input{ball={input[0x8ea7],input[0x8ea8]},carrier=i32(v[2]),random=state(raw[pos-65536-44:]),precision=r.Precision(v[1])}
  copy(i.snapshot[:],raw[pos:pos+134]);pos+=134;expected:=raw[pos:pos+134];pos+=134
  for j in 0..<40{copy(i.players[j][:],input[0x4796+j*446:0x4796+(j+1)*446])}
  for side in 0..<2{for j in 0..<11{at:=0xe000+side*32+j*2;i.tactics[side][j]=u16(input[at])|u16(input[at+1])<<8}}
  for cell in 0..<108{for side in 0..<2{at:=0x215e+cell*90;i.counts[cell][side]=i8(input[at+88+side]);for j in 0..<int(max(i.counts[cell][side],0)){token:=u32le(input[at+(side*11+j)*4:]);if token<0x20004796||(token-0x20004796)%446!=0||(token-0x20004796)/446>=40{fail(k,"input pointer")};i.cells[cell][side][j]=u8((token-0x20004796)/446)}}}
  o,ok:=g.commentary_replay(i,table[:]);if !ok{fail(k,"domain")}
  if o.random!=(r.State{crt=v[6],index=int(v[7]),bias=v[8]})||len(o.draws)!=int(v[9]){fail(k,"PRNG/count")}
  for x,j in o.snapshot{if x!=expected[j]{fmt.eprintln("snapshot",k,j,x,expected[j]);fail(k,"snapshot")}}
  if pos+len(o.draws)*40>len(raw){os.exit(2)}
  for d,j in o.draws{a:=raw[pos+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fmt.eprintln("draw",k,j,d.site,u32le(a),d.bound,i32(u32le(a[4:])));fail(k,"ordered RNG")}}
  pos+=len(o.draws)*40;total+=len(o.draws);delete(o.draws)
 }
 if pos!=len(raw){os.exit(2)};fmt.printf("cases=384 RNG=%d mismatches=0\n",total)
}
