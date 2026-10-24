package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("commentary-filters case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+196608*472||u32le(raw[4:])!=196608||u32le(raw[8:])!=472{os.exit(2)};defer delete(raw)
 weather:=u32le(raw)==0x31574d43;if !weather&&u32le(raw)!=0x31464d43{os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 draws,replaced,previous_changes:=0,0,0
 for k in 0..<196608 {
  row:=raw[12+k*472:];v:[24]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k){fail(k,"ID")}
  i:=g.Commentary_Filter_Input{match_present=v[2]!=0,match_side=u8(v[3]),x=i8(v[4]),y=i8(v[5]),write_index=i16(v[6]),history_count=i16(v[7]),random=state(row[40:]),precision=r.Precision(v[1])};copy(i.incoming[:],row[96:110]);copy(i.previous[:],row[110:124])
  value:i16;random:r.State;trace:r.Draw_Trace;after,prev_after:[14]u8;ok:bool
  if weather {
   o,valid:=g.commentary_weather({code=i16(u16(i.incoming[0])|u16(i.incoming[1])<<8),weather=v[8],pitch=u8(v[9]),random=i.random,precision=i.precision},table[:]);ok=valid;value=o.code;random=o.random;trace=o.draws;after=i.incoming;prev_after=i.previous
  }else{o,valid:=g.commentary_filter(i,table[:]);ok=valid;value=o.value;random=o.random;trace=o.draws;after=o.incoming;prev_after=o.previous}
  if !ok{fail(k,"domain")}
  if i32(value)!=i32(v[16])||random!=state(row[52:])||trace.count!=v[17]{fmt.eprintln("result",k,value,i32(v[16]),trace.count,v[17],"codes",i.incoming[:2],i.previous[:2],"pattern",k/3/4096);fail(k,"return/state")}
  for x,j in after{if x!=row[124+j]{fmt.eprintln("incoming byte",j,x,row[124+j]);fail(k,"incoming")}}
  for x,j in prev_after{if x!=row[138+j]{fail(k,"previous")}}
  for j in 0..<int(trace.count){d:=trace.records[j];b:=row[152+j*40:];if d.site!=u32le(b)||d.bound!=i32(u32le(b[4:]))||d.result!=i32(u32le(b[8:]))||d.before!=state(b[12:])||d.after!=state(b[24:])||d.depth!=u32le(b[36:]){fail(k,"ordered RNG")}}
  for j in int(trace.count)..<8{for b in row[152+j*40:152+(j+1)*40]{if b!=0{fail(k,"unused RNG")}}}
  draws+=int(trace.count);changed:bool=value!=0;if weather{changed=value!=i16(u16(i.incoming[0])|u16(i.incoming[1])<<8)};replaced+=int(changed);previous_changes+=int(prev_after!=i.previous)
 }
 fmt.printf("cases=196608 weather=%t replacements=%d previous_changes=%d RNG=%d mismatches=0\n",weather,replaced,previous_changes,draws)
}
