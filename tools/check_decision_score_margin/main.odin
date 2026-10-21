package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State {return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,kind:string){fmt.eprintf("score-margin mismatch case=%d kind=%s\n",k,kind);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<16 || u32le(raw)!=0x314d5344 || u32le(raw[8:])!=768 || u32le(raw[12:])!=44 {os.exit(2)};defer delete(raw)
 tr,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(tr)!=51000*4 {os.exit(2)};defer delete(tr)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tr[i*4:]))}
 count:=int(u32le(raw[4:]));if count!=27648 {os.exit(2)}
 pos:=16;draws,adjusted,skipped,signed_negative,wrapped:=0,0,0,0,0
 for k in 0..<count {
  if pos+1600>len(raw) {os.exit(2)};row:=raw[pos:pos+64];before:=raw[pos+64:pos+832];after:=raw[pos+832:pos+1600];pos+=1600
  dc:=int(u32le(row[60:]));if dc>8 || pos+dc*44>len(raw) {os.exit(2)}
  input:g.Decision_Score_Margin_Input
  input.side=u8(u32le(row[8:]));input.match_byte=u8(u32le(row[12:]));input.has_match=true;input.slot=i8(u32le(row[16:]));for side in 0..<2 {for &word in input.tactics[side] {word=u16(u32le(row[20:]))}};input.record5b=i8(u32le(row[24:]));input.source100=u8(u32le(row[28:]));input.random=state(row[32:]);input.precision=r.Precision(u32le(row[4:]));copy(input.frame[:],before)
  model,valid:=g.decision_score_margin(input,table[:]);if !valid {fail(k,"domain")}
  if model.source100!=u8(u32le(row[44:])) || model.random!=state(row[48:]) || int(model.draws.count)!=dc {fail(k,"source100/RNG/count")}
  if input.source100==0 && model.source100==255 {wrapped+=1}
  for value,j in model.frame {if value!=after[j] {fail(k,"complete frame")}}
  for j in 0..<dc {a:=raw[pos+j*44:];d:=model.draws.records[j];if d.site!=u32le(a) || d.depth!=u32le(a[4:]) || u32le(a[8:])!=0xffffffff || d.bound!=i32(u32le(a[12:])) || d.result!=i32(u32le(a[16:])) || d.before!=state(a[20:]) || d.after!=state(a[32:]) {fail(k,"RNG event")}}
  pos+=dc*44;draws+=dc
  if model.adjusted {adjusted+=1};if dc==0 {skipped+=1};if input.record5b<0 {signed_negative+=1}
 }
 if pos!=len(raw) || draws==0 || adjusted==0 || skipped==0 || signed_negative==0 || wrapped==0 {os.exit(2)}
 fmt.printf("score-margin cases=%d draws=%d adjusted=%d flag_skipped=%d signed_negative=%d wrapped=%d mismatches=0\n",count,draws,adjusted,skipped,signed_negative,wrapped)
}
