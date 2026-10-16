package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64 {return u64(u32le(b))|u64(u32le(b[4:]))<<32}
state :: proc(b:[]u8)->r.State {return r.State{u32le(b),int(u32le(b[4:])),u32le(b[8:])}}
score_fixed :: proc(b:[]u8)->(value:i128,ok:bool) {
 mantissa:=u64le(b);word:=u16le(b[8:]);exponent:=int(word&0x7fff)
 if exponent==0 && mantissa==0 {return 0,true}
 if exponent==0 || exponent==32767 {return 0,false}
 shift:=exponent-16383-63+48
 if shift>=0 {if shift>60 {return 0,false};value=i128(mantissa)<<uint(shift)} else {
  count:= -shift;if count>=64 || mantissa&((u64(1)<<uint(count))-1)!=0 {return 0,false};value=i128(mantissa>>uint(count))
 }
 if word&0x8000!=0 {value= -value};return value,true
}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+12288*3144 || u32le(raw)!=0x3142484e || u32le(raw[4:])!=12288 || u32le(raw[8:])!=3144 {os.exit(2)};defer delete(raw)
 t,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(t)!=51000*4 {os.exit(2)};defer delete(t)
 table:[51000]i32;for &v,i in table {v=i32(u32le(t[i*4:]));if v<0 || v>65535 {os.exit(2)}}
 draws,events:=0,0
 for k in 0..<12288 {
  b:=raw[12+k*3144:];input:g.Neighbor_Input;offset:=0
  for side in 0..<2 {for &cell in input.cells[side] {cell.count=i8(b[offset]);offset+=1;copy(cell.ids[:],b[offset:offset+11]);offset+=11}}
  for &p in input.state.players {p.slot=i8(b[offset]);p.side=i8(b[offset+1]);p.x=i8(b[offset+2]);p.y=i8(b[offset+3]);p.busy=b[offset+4];p.has_match=b[offset+5];offset+=6}
  for side in 0..<2 {for &word in input.state.tactics[side] {word=u16le(b[offset:]);offset+=2}}
  input.subject_index=b[offset];input.attribute_105=b[offset+1];input.attribute_107=b[offset+2];input.incoming_x=b[offset+3];input.incoming_y=b[offset+4];offset+=5
  input.random=state(b[offset:]);offset+=12;input.precision=n.Precision(u32le(b[offset:]));offset+=4
  out,ok:=g.neighbor_choice_zero(input,table[:]);o:=b[offset:]
  mismatch:=!ok || u8(out.accepted)!=o[0] || out.x!=o[1] || out.y!=o[2] || out.draws.count!=u32le(o[3:]) || out.event_count!=u32le(o[87:]) || out.random!=state(o[235:])
  for i in 0..<2 {d:=o[7+i*40:];actual:=out.draws.records[i];mismatch=mismatch || actual.site!=u32le(d) || actual.depth!=u32le(d[4:]) || actual.bound!=i32(u32le(d[8:])) || actual.result!=i32(u32le(d[12:])) || actual.before!=state(d[16:]) || actual.after!=state(d[28:])}
  for i in 2..<8 {if out.draws.records[i]!=(r.Draw_Record{}) {mismatch=true}}
  for i in 0..<9 {
   e:=o[91+i*16:];score,valid:=score_fixed(e[2:]);actual:=out.events[i]
   if !valid || actual.x!=e[0] || actual.y!=e[1] || actual.score!=score || actual.best_before!=u32le(e[12:]) {fmt.eprintf("event mismatch case=%d event=%d xy=%d,%d/%d,%d score=%v/%v best=%x/%x\n",k,i,actual.x,actual.y,e[0],e[1],actual.score,score,actual.best_before,u32le(e[12:]));mismatch=true;break}
  }
  if mismatch {fmt.eprintf("neighbor mismatch case=%d ok=%v selected=%d,%d/%d,%d draws=%d/%d events=%d/%d\n",k,ok,out.x,out.y,o[1],o[2],out.draws.count,u32le(o[3:]),out.event_count,u32le(o[87:]));os.exit(3)}
  draws+=int(out.draws.count);events+=int(out.event_count)
 }
 fmt.printf("cases=12288 mismatches=0 draws=%d events=%d\n",draws,events)
}
