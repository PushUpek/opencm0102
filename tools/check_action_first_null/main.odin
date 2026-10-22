package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import rec "../../src/sim/records"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-first-null mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=3344+12288*691||u32le(raw)!=0x314e4641||u32le(raw[4:])!=12288||u32le(raw[8:])!=691||u32le(raw[12:])!=3328 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 faults,returns,total,updates,active:=0,0,0,0,0
 for k in 0..<12288 {
  b:=raw[3344+k*691:];present:=u32le(b[8:])!=0;precision:=n.Precision(u32le(b[4:]));if u32le(b)!=u32(k)||u32le(b[8:])>1 {fail(k,"fixture")}
  prefix,ok:=g.action_severity_prefix(state(b[48:]),table[:],precision);if !ok {fail(k,"prefix domain")}
  random:=prefix.random;severity:=prefix.severity;kind:=prefix.injury_kind;factors:=prefix.factor_bits;draw_count:=int(prefix.draw_count)
  for j in 0..<draw_count {d:=prefix.draws[j];p:=b[251+j*40:];if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"prefix RNG")}}
  recovery:=rec.Recovery_Refresh_Input{record_present=true,record_count=8,info34=i8(i32(u32le(b[24:]))),id=i32(u32le(b[28:])),info_present=u32le(b[32:])!=0,index_limit=i32(u32le(b[36:])),club24=u32le(b[40:])!=0,club39=u32le(b[44:])!=0,precision=precision}
  copy(recovery.row[:],b[72:103]);copy(recovery.current[:],b[134:142]);copy(recovery.date_scratch[:],b[142:150]);row:=recovery.row;scratch:=recovery.date_scratch;token:u32;class_calls,copy_calls,elapsed:=0,0,0
  if present {
   refreshed,lookup_token,lookup_ok:=rec.recovery_lookup_clubless(recovery,9);if !lookup_ok {fail(k,"lookup domain")};token=lookup_token;row=refreshed.row;scratch=refreshed.date_scratch;copy_calls=int(refreshed.updated);elapsed=int(refreshed.elapsed)
   if token!=0 {
    cls,class_ok:=rec.injury_class(u32(b[158+int(token)-1]),raw[16:3344]);if !class_ok {fail(k,"class domain")};kind[1]=cls;factors[1]=0x40c00000;class_calls=1
    before:=random;value,draw_ok:=r.bounded(&random,table[:],25,precision);if !draw_ok {fail(k,"injury RNG domain")};p:=b[251+draw_count*40:]
    if u32le(p)!=0x6cfff9||u32le(p[4:])!=0||i32(u32le(p[8:]))!=25||i32(u32le(p[12:]))!=value||state(p[16:])!=before||state(p[28:])!=random {fail(k,"injury RNG")};draw_count+=1
    if value!=0 {severity[1]=i8(u8(severity[1])<<1)};active+=1
   }
   if u32le(b[167:])!=1||u32le(b[171:])!=0x6d0039||u32le(b[175:])!=0||u32le(b[179:])!=0x6d||u32le(b[183:])!=0||u32le(b[187:])!=0x20001000||i32(u32le(b[191:]))!= -64||u32le(b[199:])!=7 {fail(k,"actual original null-read exception")}
   for side in 0..<2 {if i32(severity[side])!=i32(u32le(b[203+side*4:]))||i32(kind[side])!=i32(u32le(b[211+side*4:]))||factors[side]!=u32le(b[219+side*4:]) {fail(k,"pre-fault locals")}}
   faults+=1
  }else{
   for v in b[167:195] {if v!=0 {fail(k,"unexpected control fault")}};for v in b[199:227] {if v!=0 {fail(k,"unexpected control capture")}};returns+=1
  }
  if u32le(b[195:])!=u32(precision==.Bits_24?0x7f:precision==.Bits_53?0x27f:0x37f)||state(b[60:])!=random||u32le(b[247:])!=u32(draw_count) {fail(k,"CW/final RNG/count")}
  for v,i in row {if v!=b[103+i] {fail(k,"row writes before fault")}};for v,i in scratch {if v!=b[150+i] {fail(k,"scratch writes before fault")}}
  if u32le(b[227:])!=token||u32le(b[231:])!=u32(present)||u32le(b[235:])!=u32(class_calls)||u32le(b[239:])!=u32(copy_calls)||i32(u32le(b[243:]))!=i32(elapsed) {fail(k,"pre-fault helper counts")}
  for v in b[251+draw_count*40:691] {if v!=0 {fail(k,"unused trace")}};total+=draw_count;updates+=copy_calls
 }
 // Start from otherwise accepted inputs and change only the first token.
 owner:^rec.Event_Registry
 valid:=g.Action_Low_Event_Input{tokens={1,2}}
 valid.risk.link=.Distinct;valid.risk.first.precision=.Bits_24;valid.risk.first.field4d=0x457a0000;valid.risk.first.info2d=10;valid.risk.first.recovery={record_present=true,id=8,record_count=8,index_limit=8}
 valid.risk.second_field4d=0x457a0000;valid.risk.second_info2d=10;valid.risk.second_recovery={record_present=true,id=9,record_count=8,index_limit=8}
 for side in 0..<2 {rec.recovery_put32(valid.players[side][0x4d:],0x457a0000);rec.recovery_put32(valid.players[side][0x69:],u32(1+side*2));rec.recovery_put32(valid.players[side][0x6d:],u32(2+side*2))}
 _,accepted:=g.action_low_event(valid,table[:]);if !accepted {fail(0,"low guard control rejected")}
 _,accepted=g.action_risk_loop({base=valid,commands={1,1}},table[:],&owner);if !accepted {fail(0,"risk-loop guard control rejected")};if err:=rec.delete_event_registry(&owner);err!=nil {fail(0,"guard control cleanup")}
 _,accepted=g.action_single_event(valid,1,table[:],&owner);if !accepted {fail(0,"flagged guard control rejected")};if err:=rec.delete_event_registry(&owner);err!=nil {fail(0,"guard control cleanup")}
 invalid:=valid;invalid.tokens[0]=0
 _,accepted=g.action_low_event(invalid,table[:]);if accepted {fail(0,"low API accepted invalid first-null")}
 _,accepted=g.action_risk_loop({base=invalid,commands={1,1}},table[:],&owner);if accepted||owner!=nil {fail(0,"risk-loop API accepted invalid first-null")}
 _,accepted=g.action_single_event(invalid,1,table[:],&owner);if accepted||owner!=nil {fail(0,"flagged API accepted invalid first-null")}
 fmt.printf("cases=12288 original_null_read_faults=%d actual_empty_returns=%d updates=%d active=%d RNG=%d mismatches=0\n",faults,returns,updates,active,total)
}
