package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintln("first-risk-live",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=4{os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12{os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if u32le(raw)!=0x314c5246||u32le(raw[8:])!=1322||count<=0||count>32||len(raw)!=12+count*1322{os.exit(2)};tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table{v=i32(u32le(tb[j*4:]))};inputs,ie:=os.read_entire_file(os.args[3],context.allocator);if ie!=nil{os.exit(2)};defer delete(inputs);pos:=0;draws,updates,active,hinted:=0,0,0,0
 for k in 0..<count{b:=raw[12+k*1322:];if pos+8>len(inputs)||u32le(inputs[pos:])!=u32(k){os.exit(2)};rows:=int(u32le(inputs[pos+4:]));pos+=8;if rows<0||rows>32769||u32(rows)!=u32le(b[1302:])||pos+rows*48+3328>len(inputs){os.exit(2)}
  injuries:=make([][48]u8,rows);for &v,j in injuries{copy(v[:],inputs[pos+j*48:pos+(j+1)*48])};pos+=rows*48;classes:=inputs[pos:pos+3328];pos+=3328
  i:g.Action_First_Risk_Input;i.random=state(b[32:]);i.precision=n.Precision(u32le(b[4:]));i.field4d=u32le(b[524+0x4d:]);i.info2d=i8(b[1080+0x2d]);i.injury_rows=injuries;i.injury_classes=classes
  i.recovery={record_present=true,info_present=u32le(b[970+0x61:])!=0,id=i32(u32le(b[970:])),record_count=i32(u32le(b[1294:])),index_limit=i32(u32le(b[1298:])),club24=u32le(b[970+0x24:])!=0,club39=u32le(b[970+0x39:])!=0,info34=i8(b[1144+0x34])};copy(i.recovery.row[:],b[1208:1239]);copy(i.recovery.current[:],b[1270:1278]);copy(i.recovery.date_scratch[:],b[1278:1286]);out,ok:=g.action_first_risk(i,table[:]);delete(injuries)
  if !ok||u32le(b)!=u32(k)||out.random!=state(b[44:])||out.lookup_token!=u32le(b[1306:])||u32(out.hint)!=u32le(b[1310:])||out.hint_calls!=u32le(b[1314:])||out.lookup_calls!=u32le(b[1318:]){fmt.eprintln(out.random,out.lookup_token,out.hint,out.hint_calls);fail(k,"state/lookup/hint")}
  for j in 0..<2{if i32(out.severity[j])!=i32(u32le(b[56+j*4:]))||i32(out.injury_kind[j])!=i32(u32le(b[64+j*4:]))||out.factor_bits[j]!=u32le(b[72+j*4:]){fail(k,"risk locals")}};for v,j in out.recovery.row{if v!=b[1239+j]{fail(k,"recovery row")}};for v,j in out.recovery.date_scratch{if v!=b[1286+j]{fail(k,"date scratch")}}
  n_draws:=int(out.prefix.draw_count)+int(out.injury_draw_called);if u32(n_draws)!=u32le(b[80:]){fail(k,"count")};for j in 0..<n_draws{d:=j<int(out.prefix.draw_count)?out.prefix.draws[j]:out.injury_draw;a:=b[84+j*40:];if d.site!=u32le(a)||d.depth!=u32le(a[4:])||d.bound!=i32(u32le(a[8:]))||d.result!=i32(u32le(a[12:]))||d.before!=state(a[16:])||d.after!=state(a[28:]){fail(k,"ordered RNG")}};draws+=n_draws;updates+=int(out.recovery.updated);active+=int(out.lookup_token!=0);hinted+=int(out.hint!=0)
 };if pos!=len(inputs){os.exit(2)};fmt.printf("cases=%d updates=%d active=%d hints=%d RNG=%d mismatches=0\n",count,updates,active,hinted,draws)
}
