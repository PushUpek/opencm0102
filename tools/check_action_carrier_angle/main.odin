package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
word :: proc(b:[]u8)->i16{return i16(u16(b[0])|u16(b[1])<<8)}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintln("carrier angle",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+12288*2124||u32le(raw)!=0x314c4741||u32le(raw[4:])!=12288||u32le(raw[8:])!=2124{os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 total:=0
 for k in 0..<12288{
  b:=raw[12+k*2124:];if u32le(b)!=u32(k){fail(k,"ID")}
  i:=g.Action_Carrier_Angle_Input{from={i8(u32le(b[8:])),i8(u32le(b[12:]))},to={i8(u32le(b[16:])),i8(u32le(b[20:]))},info30=i8(b[988]),info3b=i8(b[989]),random=state(b[40:]),precision=r.Precision(u32le(b[4:]))}
  copy(i.player[:],b[96:542]);for &a,j in i.angles{a=word(b[990+j*2:])}
  o,ok:=g.action_carrier_angle(i,table[:]);if !ok{fail(k,"domain")}
  if o.random!=state(b[52:])||o.draws.count!=u32le(b[64:]){fail(k,"state/count")}
  for x,j in o.player{if x!=b[542+j]{fmt.eprintln(j,x,b[542+j]);fail(k,"player")}}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=b[1804+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fail(k,"ordered RNG")}}
  total+=int(o.draws.count)
 }
 fmt.printf("cases=12288 RNG=%d mismatches=0\n",total)
}
