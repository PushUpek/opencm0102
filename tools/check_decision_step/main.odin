package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State {return r.State{u32le(b),int(u32le(b[4:])),u32le(b[8:])}}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<8 || u32le(raw)!=0x32545344 {os.exit(2)};defer delete(raw)
 count:=int(u32le(raw[4:]));if len(raw)!=8+count*8926 {os.exit(2)}
 t,e2:=os.read_entire_file(os.args[2],context.allocator);if e2!=nil || len(t)!=51000*4 {os.exit(2)};defer delete(t)
 table:[51000]i32;for &v,i in table {v=i32(u32le(t[i*4:]));if v<0 || v>65535 {os.exit(2)}}
 draws,recursive,normal,mode4:=0,0,0,0
 for index in 0..<count {
  b:=raw[8+index*8926:];input:g.Decision_Input;p:=&input.pressure;p.precision=n.Precision(u32le(b));p.list_present=b[5657]!=0;p.existing_count=u16(b[5658]);p.count=i8(b[5656]);copy(p.candidates[:],b[5659:5670])
  for i in 0..<12 {copy(p.players[i][:],b[4+i*446:4+(i+1)*446])}
  for side in 0..<2 {for slot in 0..<11 {p.tactics[side][slot]=u16le(b[5356+(side*11+slot)*2:])};copy(p.roles[side][:],b[5400+side*128:5528+side*128])}
  c:=b[5670:];input.score=g.Score_Context_Input{c[0],c[1],c[2],c[3],c[4],c[5],i16(u16le(c[6:])),u16le(c[8:]),i16(u16le(c[10:]))}
  input.match_flag=b[5682];input.cached=i32(u32le(b[5683:]));input.random=state(b[5687:]);copy(input.frame[:],b[5699:6467])
  result,ok:=g.decision_step(input,table[:]);expected:=b[6467:]
  mismatch:=!ok || result.exit_id!=u32le(expected) || result.player_29!=u16le(expected[4:]) || result.cached_after!=i32(u32le(expected[6:])) || result.bl!=expected[10]
  mismatch=mismatch || result.pressure_called!=(expected[11]!=0) || result.pressure_count!=i8(expected[12]) || result.pressure_sum!=i16(u16le(expected[13:]))
  for value,k in result.frame {if value!=expected[15+k] {fmt.eprintf("frame mismatch case=%d offset=%x got=%x expected=%x\n",index,k,value,expected[15+k]);mismatch=true;break}}
  mismatch=mismatch || result.random!=state(expected[783:]) || result.draws.count!=u32le(expected[795:]) || result.list_count!=u16le(expected[1119:])
  for draw,k in result.draws.records {
   d:=expected[799+k*40:];if draw.site!=u32le(d) || draw.depth!=u32le(d[4:]) || draw.bound!=i32(u32le(d[8:])) || draw.result!=i32(u32le(d[12:])) || draw.before!=state(d[16:]) || draw.after!=state(d[28:]) {fmt.eprintf("draw mismatch case=%d call=%d\n",index,k);mismatch=true;break}
  }
  for k in 0..<3 {
   payload:[446]u8
   if p.existing_count!=0 && k==0 {payload=p.players[11]} else if k-int(p.existing_count)>=0 && k-int(p.existing_count)<int(result.appended_count) {payload=result.payloads[k-int(p.existing_count)]}
   for value,j in payload {if value!=expected[1121+k*446+j] {fmt.eprintf("payload mismatch case=%d slot=%d byte=%d\n",index,k,j);mismatch=true;break}}
  }
  if mismatch {fmt.eprintf("decision mismatch case=%d PC=%d result=%v/%v/%v expected=%v/%v/%v\n",index,p.precision,result.exit_id,result.player_29,result.bl,u32le(expected),u16le(expected[4:]),expected[10]);os.exit(3)}
  draws+=int(result.draws.count);for k in 0..<int(result.draws.count) {if result.draws.records[k].depth>0 {recursive+=1}}
  if result.exit_id==0 {normal+=1} else {mode4+=1}
 }
 fmt.printf("cases=%d mismatches=0 normal=%d mode4=%d draws=%d recursive=%d\n",count,normal,mode4,draws,recursive)
}
