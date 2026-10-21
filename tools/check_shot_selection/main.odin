package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
put32 :: proc(b:[]u8,at:int,v:u32){for j in 0..<4 {b[at+j]=u8(v>>uint(8*j))}}
fail :: proc(k:int,kind:string){fmt.eprintf("shot selection mismatch case=%d kind=%s\n",k,kind);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 && len(os.args)!=4 {os.exit(1)};base:=len(os.args)==4;full:=base && os.args[3]=="full";raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<16 || u32le(raw)!=0x31534843 || (u32le(raw[4:])!=1536 && u32le(raw[4:])!=10608) || u32le(raw[8:])!=65536 || u32le(raw[12:])!=44 {os.exit(2)};defer delete(raw)
 bytes,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(bytes)!=51000*4 {os.exit(2)};defer delete(bytes);table:[51000]i32;for &v,j in table {v=i32(u32le(bytes[j*4:]))}
 total:=int(u32le(raw[4:]));pos:=16;early,continued,draws_count:=0,0,0;actions:[256]int
 for k in 0..<total {
  if pos+40+44+131072+44>len(raw) {os.exit(2)};row:=raw[pos:pos+40];pos+=40;tactics:=raw[pos:pos+44];pos+=44;before:=raw[pos:pos+65536];pos+=65536;result:=raw[pos:pos+44];pos+=44;after:=raw[pos:pos+65536];pos+=65536;dc:=int(u32le(result[40:]));if dc>64 || pos+dc*44>len(raw) {os.exit(2)};draws:=raw[pos:pos+dc*44];pos+=dc*44
  input:g.Shot_Selection_Input;input.subject=u8(u32le(row[8:]));input.match_state=i8(u32le(row[12:]));input.target_angle=i16(u32le(row[16:]));input.action=u8(u32le(row[20:]));input.message=u16(u32le(row[24:]));input.random=state(row[28:]);input.precision=r.Precision(u32le(row[4:]))
  for &player,j in input.players {copy(player[:],before[0x4796+j*446:0x4796+(j+1)*446])};for side in 0..<2 {input.cached[side]=u32le(before[0xf59e+side*4:]);for j in 0..<11 {at:=(side*11+j)*2;input.tactics[side][j]=u16(tactics[at])|u16(tactics[at+1])<<8}}
  model,ok:=g.shot_selection(input,table[:]);if !ok {fail(k,"port domain")}
  score:=model.score
  if base && !full {full,base_ok:=g.shot_base(input,table[:]);if !base_ok {fail(k,"base port domain")};model=full.selection;score=full.score}
  if full {result,full_ok:=g.shot_score({selection=input,weather=i8(before[0x4756]),pitch=i8(before[1])},table[:]);if !full_ok {fail(k,"full shot domain")};model=result.selection;score=result.score}
  if (!full && u32(!model.early)!=u32le(result)) || u32(model.action)!=u32le(result[4:]) || u32(model.message)!=u32le(result[8:]) || i32(score)!=i32(u32le(result[12:])) || model.random!=state(result[28:]) || model.draw_count!=dc {fmt.eprintf("actual action=%d early=%v score=%d RNG=%v draws=%d expected action=%d score=%d RNG=%v draws=%d\n",model.action,model.early,score,model.random,model.draw_count,u32le(result[4:]),i32(u32le(result[12:])),state(result[28:]),dc);fail(k,"result/RNG")}
  if !full && !model.early && (i32(model.adjustment)!=i32(u32le(result[16:])) || model.distance_bits!=u32le(result[20:]) || model.keeper.selected!=u32le(result[24:])) {fail(k,"prefix locals")}
  expected:[65536]u8;copy(expected[:],before);for &player,j in model.keeper.players {copy(expected[0x4796+j*446:0x4796+(j+1)*446],player[:])};for side in 0..<2 {put32(expected[:],0xf59e+4*side,model.keeper.cached[side])}
  for value,j in expected {if value!=after[j] {fail(k,"complete match writes")}}
  for j in 0..<dc {d:=draws[j*44:];want:=model.draws[j];if want.site!=u32le(d) || want.depth!=u32le(d[4:]) || u32le(d[8:])!=0xffffffff || want.bound!=i32(u32le(d[12:])) || want.result!=i32(u32le(d[16:])) || want.before!=state(d[20:]) || want.after!=state(d[32:]) {fmt.eprintf("draw=%d actual=%v expected site=%x bound=%d result=%d\n",j,want,u32le(d),i32(u32le(d[12:])),i32(u32le(d[16:])));fail(k,"ordered RNG")}}
  if model.early {early+=1}else{continued+=1};draws_count+=dc;actions[model.action]+=1
 }
 if pos!=len(raw) || early==0 || continued==0 || draws_count==0 {os.exit(2)}
 fmt.printf("shot-selection cases=%d early=%d continued=%d draws=%d mismatches=0\n",total,early,continued,draws_count)
 for count,action in actions {if count>0 {fmt.printf("action=%d cases=%d\n",action,count)}}
}
