package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("reaction mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 prefix :: 12+51000*4
 if len(raw)!=prefix+10240*1374 || u32le(raw)!=0x3142524e || u32le(raw[4:])!=10240 || u32le(raw[8:])!=1374 {os.exit(2)}
 table:=make([]i32,51000);defer delete(table)
 for j in 0..<51000 {table[j]=i32(u32le(raw[12+j*4:]))}
 reactions:[5]int;draws:int
 for k in 0..<10240 {
  b:=raw[prefix+k*1374:];v:[12]u32
  for j in 0..<12 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k) {fail(k,0)}
  input:r.Notify_Reaction_Input
  input.message.first=v[1];input.message.kind=v[2];input.message.source_id=v[3];input.message.route=1
  input.message.names={100,101,102};input.message.source_word10=0x5a5a;input.message.source_word12=0x5a5a
  input.message.current={0x37,0x37,0x37,0x37,0x37,0x37,0x37,0x37};input.message.global_flag=0x42
  input.source59=u8(v[4]);input.source57=u8(v[5]);input.source5d=u8(v[6]);input.row12=u8(v[7]);input.row13=u8(v[8]);input.global_flags=u8(v[9])
  state:=rng.State{u32le(b[1358:]),int(v[10]),v[11]}
  profile:=u32le(b[1254:]);scenario:=u32le(b[1354:])
  club:r.Notify_Reaction_Club_Input;club.reaction=input;club.manager_present=profile!=0||scenario>=1;club.source_rel_present=profile!=1;club.manager_rel_present=profile!=2
  if scenario==0 {club.manager_present=profile!=0}
  if scenario<3 {club.manager_rel_present=club.source_rel_present}
  for j in 0..<6 {club.source_rel[j]=u32le(b[1258+j*4:]);club.manager_rel[j]=u32le(b[1282+j*4:])}
  result:r.Notify_Reaction_Club_Result;out:r.Notify_Reaction_Result;manager_after:=club.manager_rel
  resolved:u32=0xffff_ffff;ok:bool
  if scenario<3 {
   aliased:r.Notify_Reaction_Alias_Input;aliased.club=club;aliased.shared_rel=true;aliased.same_person=scenario!=0
   alias_out,alias_ok:=r.notify_reaction_aliased(aliased,&state,table);ok=alias_ok;result=alias_out.club;manager_after=alias_out.manager_rel;out=result.reaction
  } else if scenario<6 {
   result,ok=r.notify_reaction_with_club(club,&state,table);out=result.reaction
  } else {
   fallback:r.Notify_Reaction_Fallback_Input;fallback.message=input.message;fallback.count=i32(u32le(b[1366:]));fallback.mapped_index=i32(u32le(b[1370:]));fallback.player_base=0x10000000;fallback.club_present=scenario!=9;fallback.source61_present=scenario==9
   f,f_ok:=r.notify_reaction_81_fallback(fallback,&state,table);ok=f_ok
   out.message=f.message;out.trace=f.trace;out.row12=input.row12;out.row13=input.row13;out.global_flags=input.global_flags
   result.source_rel=club.source_rel
   if f.resolved_player!=0 {resolved=(f.resolved_player-0x10000000)/80}
  }
  if resolved!=u32le(b[1362:]) {fail(k,1362)}
  if result.helper_trace!=u32le(b[68:]) {fail(k,68)}
  for j in 0..<6 {if result.source_rel[j]!=u32le(b[1306+j*4:]) || manager_after[j]!=u32le(b[1330+j*4:]) {fail(k,1306+j*4)}}
  if !ok || u32le(b[48:])!=1 || state.index!=int(u32le(b[52:])) || state.bias!=u32le(b[56:]) || state.crt!=u32le(b[60:]) || out.trace.count!=u32le(b[64:]) {fail(k,1)}
  for j in 0..<4 {
   off:=72+j*20;d:=out.trace.records[j]
   if u32le(b[off:])!=d.site || i32(u32le(b[off+4:]))!=d.bound || i32(u32le(b[off+8:]))!=d.result || int(u32le(b[off+12:]))!=d.before.index || int(u32le(b[off+16:]))!=d.after.index {fail(k,2+j)}
  }
  for j in 0..<222 {if out.message[j]!=b[152+j] {fail(k,152+j)}}
  expected:[880]u8;for &byte in expected[:] {byte=0x69}
  if scenario>=6 {
   value:=u32le(b[1370:])
   for j in 0..<4 {expected[248+int(v[3])*79+j]=u8(value>>u32(j*8))}
  }
  expected[int(v[3])*31+0x12]=out.row12;expected[int(v[3])*31+0x13]=out.row13;expected[248+int(v[3])*79+12]=out.global_flags
  for j in 0..<880 {if expected[j]!=b[374+j] {fail(k,374+j)}}
  reaction:=i32(u32le(out.message[41:]));reactions[int(reaction+1)]+=1;draws+=int(out.trace.count)
 }
 fmt.printf("cases=10240 mismatches=0 draws=%d reactions=%v\n",draws,reactions)
}
