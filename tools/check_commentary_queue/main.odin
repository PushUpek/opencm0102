package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("commentary-queue case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)==4&&os.args[1]=="--render-rng-live"{check_render_rng_live(os.args[2],os.args[3]);return}
 if len(os.args)!=3{os.exit(1)}
 if os.args[1]=="--display-live"{check_display_live(os.args[2]);return}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+6144*23512||u32le(b)!=0x31514d43||u32le(b[4:])!=6144||u32le(b[8:])!=23512{os.exit(2)};defer delete(b)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 draws:=0
 for k in 0..<6144 {
  row:=b[12+k*23512:];v:[34]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k){fail(k,"ID")}
  i:=g.Commentary_Queue_Input{code=i16(v[2]),player=u8(v[3]),side=u8(v[4]),other=u8(v[5]),other_side=u8(v[6]),extra=v[7],period=i16(v[8]),clock=i16(v[9]),minute_clock=v[10]!=0,match_mode=2,definition={kind=u8(v[11]),history=i8(v[12]),urgent=v[13]!=0,clear=v[14]!=0,count=i16(v[15]),bound=i32(v[16])},random=state(row[100:]),precision=r.Precision(v[1])}
  for &x,j in i.definition.weights{x=i16(v[17+j])};for &x,j in i.kinds{x=u8(j%5)};if i.code>=0x1f40&&i.code<0x21e5{i.kinds[int(i.code)-0x1f40]=i.definition.kind}
  copy(i.queue[:],row[136:11764]);o,ok:=g.commentary_queue(i,table[:]);if !ok{fail(k,"domain")}
  if o.random!=state(row[112:])||o.draws.count!=v[31]||o.mark_offset!=v[32]||u32(o.marked)!=v[33]{fail(k,"state/mark")}
  for x,j in o.queue{if x!=row[11764+j]{fmt.eprintln("byte",j,x,row[11764+j],"definition",i.definition);fail(k,"queue bytes")}}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=row[23392+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fail(k,"ordered RNG")}}
  draws+=int(o.draws.count)
 }
 test:=g.Commentary_Queue_Input{code=0x2168,side=0,other_side=255,match_mode=0,random={crt=1,index=0,bias=0},precision=.Bits_53};_,accepted:=g.commentary_queue(test,table[:]);if accepted{fail(6144,"unsupported filter accepted")}
 test.match_mode=2;test.fixture_filter=true;_,accepted=g.commentary_queue(test,table[:]);if accepted{fail(6144,"weather filter accepted")}
 test.fixture_filter=false;test.queue[3]=1;_,accepted=g.commentary_queue(test,table[:]);if accepted{fail(6144,"replay capture accepted")}
 test.queue[3]=0;test.code=0x2153;_,accepted=g.commentary_queue(test,table[:]);if accepted{fail(6144,"recursive actor query accepted")}
 fmt.printf("cases=6144 RNG=%d mismatches=0\n",draws)
}
