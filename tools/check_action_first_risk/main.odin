package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import rec "../../src/sim/records"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-first-risk mismatch case=%d %s\n",k,s);os.exit(3)}
check_draw :: proc(k:int,d:r.Draw_Record,p:[]u8){
 if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fmt.eprintf("site=%x/%x bound=%d/%d result=%d/%d before=%v/%v after=%v/%v\n",d.site,u32le(p),d.bound,i32(u32le(p[8:])),d.result,i32(u32le(p[12:])),d.before,state(p[16:]),d.after,state(p[28:]));fail(k,"ordered RNG")}
}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 base::16+3328;row_size::659
 if len(raw)!=base+24576*row_size||u32le(raw)!=0x31524b41||u32le(raw[4:])!=24576||u32le(raw[8:])!=row_size||u32le(raw[12:])!=3328 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,updates,active,hinted:=0,0,0,0
 for k in 0..<24576 {
  b:=raw[base+k*row_size:];if u32le(b)!=u32(k) {fail(k,"id")}
  injury_rows:[9][48]u8;for &v,i in injury_rows {v[0]=b[154+i]}
  input:g.Action_First_Risk_Input;input.precision=n.Precision(u32le(b[4:]));input.field4d=u32le(b[12:]);input.info2d=i8(i32(u32le(b[16:])));input.random=state(b[44:]);input.injury_rows=injury_rows[:];input.injury_classes=raw[16:base]
  input.recovery={record_present=true,info_present=u32le(b[28:])!=0,id=i32(u32le(b[24:])),record_count=8,index_limit=i32(u32le(b[32:])),club24=u32le(b[36:])!=0,club39=u32le(b[40:])!=0,info34=i8(i32(u32le(b[20:])))}
  copy(input.recovery.row[:],b[68:99]);copy(input.recovery.current[:],b[130:138]);copy(input.recovery.date_scratch[:],b[138:146])
  out,ok:=g.action_first_risk(input,table[:]);if !ok {fail(k,"domain")}
  if out.random!=state(b[56:])||out.lookup_token!=u32le(b[187:])||u32(out.hint)!=u32le(b[191:]) {fail(k,"RNG/lookup/hint")}
  if out.lookup_calls!=u32le(b[195:])||out.class_calls!=u32le(b[199:])||out.hint_calls!=u32le(b[203:])||u32(out.recovery.updated)!=u32le(b[207:])||out.recovery.elapsed!=i32(u32le(b[211:])) {fail(k,"helper/update counts")}
  for v,i in out.recovery.row {if v!=b[99+i] {fail(k,"refreshed row")}}
  for v,i in out.recovery.date_scratch {if v!=b[146+i] {fail(k,"date scratch")}}
  for side in 0..<2 {
   if i32(out.severity[side])!=i32(u32le(b[163+side*4:]))||i32(out.injury_kind[side])!=i32(u32le(b[171+side*4:]))||out.factor_bits[side]!=u32le(b[179+side*4:]) {
    fmt.eprintf("side=%d factor expected=%08x actual=%08x\n",side,u32le(b[179+side*4:]),out.factor_bits[side]);fail(k,"locals/risk factor")
   }
  }
  count:=out.prefix.draw_count+u32(out.injury_draw_called);if count!=u32le(b[215:]) {fail(k,"draw count")}
  for j in 0..<int(out.prefix.draw_count) {check_draw(k,out.prefix.draws[j],b[219+j*40:])}
  if out.injury_draw_called {check_draw(k,out.injury_draw,b[219+int(out.prefix.draw_count)*40:])}
  for byte in b[219+int(count)*40:row_size] {if byte!=0 {fail(k,"unused trace")}}
  total+=int(count);updates+=int(out.recovery.updated);active+=int(out.lookup_token!=0);hinted+=int(out.hint!=0)
  if out.recovery.updated {
   bad:=input;bad.recovery.club24=true;_,accepted:=g.action_first_risk(bad,table[:]);if accepted {fail(k,"cold club accepted")}
   bad=input;for i in 14..<18 {bad.recovery.row[i]=0};_,accepted=g.action_first_risk(bad,table[:]);if accepted {fail(k,"cold active injury accepted")}
  }
 }
 _,bad:=n.action_first_injury_risk(0x7fc12345,10,false,0,.Bits_24);if bad {fail(0,"NaN accepted")}
 _,bad=n.action_first_injury_risk(0x3f800000,10,false,128,.Bits_24);if bad {fail(0,"signed hint overflow accepted")}
 _,bad=n.action_first_injury_risk(0x3f800000,10,false,0,n.Precision(32));if bad {fail(0,"invalid precision accepted")}
 fmt.printf("cases=24576 refreshed=%d active=%d hinted=%d RNG=%d mismatches=0\n",updates,active,hinted,total)
}
