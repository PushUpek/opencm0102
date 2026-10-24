package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("full reaction mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)}
 only_case:int = -1
 if len(os.args)==3 {only_case=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};only_case=only_case*10+int(ch-'0');if only_case>=12800 {os.exit(1)}}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 prefix :: 204012
 if len(raw)!=prefix+12800*3528 || u32le(raw)!=0x3144524e || u32le(raw[4:])!=12800 || u32le(raw[8:])!=3528 {os.exit(2)}
 table:=make([]i32,51000);defer delete(table)
 for j in 0..<51000 {table[j]=i32(u32le(raw[12+j*4:]))}
 ring:=make([][223]u8,100);defer delete(ring)
 draws,removed,checked:int
 for k in 0..<12800 {
  if only_case>=0 && k!=only_case {continue};checked+=1
  b:=raw[prefix+k*3528:];v:[12]u32;active:[10]u32
  for j in 0..<12 {v[j]=u32le(b[j*4:])}
  for j in 0..<10 {active[j]=u32le(b[1614+j*4:])}
  if v[0]!=u32(k) || v[2]!=81 || u32le(b[1602:])!=u32(k%8) {fail(k,0)}
  input:r.Notify_Active_Input
  input.message.first=v[1];input.message.kind=81;input.message.source_id=v[3];input.message.route=4
  input.message.names={100,101,102};input.message.source_word10=0x5a5a;input.message.source_word12=0x5a5a
  input.message.current={0x37,0x37,0x37,0x37,0x37,0x37,0x37,0x37};input.message.global_flag=0x42
  input.source57=u8(v[5]);input.source59=u8(v[4]);input.source5d=u8(v[6]);input.flags=active[0];input.source5b=u8(active[1]);input.morale=u8(active[2]);input.aux44=u8(active[3]);input.aux_word=u16(active[4]);input.player_is_aux=active[5]!=0
  profile:=u32le(b[1494:]);input.manager_present=true;input.source_rel_present=profile!=1;input.manager_rel_present=profile!=2
  for j in 0..<6 {input.source_rel[j]=u32le(b[1498+j*4:]);input.manager_rel[j]=u32le(b[1522+j*4:])}
  for &byte in input.mapping_row[:] {byte=0x69}
  r.recovery_put32(input.mapping_row[:],u32le(b[1610:]));input.mapping_row[12]=u8(v[9])
  r.recovery_put32(input.mapping_row[0x37:],active[6]);r.recovery_put32(input.mapping_row[0x4b:],active[7]);r.recovery_put32(input.mapping_row[0x27:],active[8]);r.recovery_put32(input.mapping_row[0x3b:],active[9])
  state:=rng.State{u32le(b[1598:]),int(v[10]),v[11]}
  frame:r.Player_Update_Full_Input
  for j in 0..<80 {frame.player[j]=b[1702+j]};frame.resolved_player=frame.player
  for j in 0..<79 {frame.mapping[j]=input.mapping_row[j]}
  frame.count=i32(u32le(b[1606:]));frame.mapped_index=i32(u32le(b[1610:]));frame.source61_present=true;frame.club_ids={0,1,2,3}
  frame.source5a=20;frame.aux_word=input.aux_word
  frame.gate.source_id=v[3];frame.gate.flags=u8(u32le(b[1690:]));frame.gate.list_present=true;frame.gate.head=1;frame.gate.nodes[0]={1,0};frame.gate.rows[0]={v[3],0,2}
  frame.event.source_id=v[3];frame.event.club_id=0;frame.event.name_values={100,101,102};frame.event.date=input.message.current;frame.event.date_flag=0x42;frame.event.handler_present=true;frame.event.handler_id=0;frame.event.count=frame.count
  frame.position=u32le(b[1694:]);frame.unread=u32(k%101);frame.counter=u32le(b[1698:]);frame.initial_text=0xa5
  for j in 0..<223 {frame.previous[j]=0xa5;frame.destination[j]=0xa5}
  mem.set(raw_data(ring),0xa5,len(ring)*223)
  out,updates,outer_slot,outer_writes,ok:=r.notify_reaction_81_delivered(input,frame,&state,table,ring)
  if outer_writes!=u32le(b[3524:]) {fail(k,3524)};for byte,j in outer_slot {if byte!=b[3301+j] {fail(k,3301+j)}}
  if !ok || u32le(b[48:])!=1 || state.index!=int(u32le(b[52:])) || state.bias!=u32le(b[56:]) || state.crt!=u32le(b[60:]) || out.trace.count!=u32le(b[64:]) || out.helper_trace!=u32le(b[68:]) {fail(k,1)}
  for j in 0..<16 {
   off:=72+j*20;d:=out.trace.records[j]
   if u32le(b[off:])!=d.site || i32(u32le(b[off+4:]))!=d.bound || i32(u32le(b[off+8:]))!=d.result || int(u32le(b[off+12:]))!=d.before.index || int(u32le(b[off+16:]))!=d.after.index {fail(k,off)}
  }
  for j in 0..<222 {if out.message[j]!=b[392+j] {fail(k,392+j)}}
  expected:[880]u8;for &byte in expected[:] {byte=0x69}
  expected[int(v[3])*31+0x12]=u8(v[7]);expected[int(v[3])*31+0x13]=u8(v[8]);copy(expected[248+int(v[3])*79:],out.mapping_row[:])
  for j in 0..<880 {if expected[j]!=b[614+j] {fail(k,614+j)}}
  for j in 0..<6 {if out.source_rel[j]!=u32le(b[1546+j*4:]) || input.manager_rel[j]!=u32le(b[1570+j*4:]) {fail(k,1546+j*4)}}
  packed:u32=0
  for j in 0..<int(out.removed_count) {code:u32=1;if out.removed[j]==0x20 {code=2};if out.removed[j]==0x40 {code=3};packed=(packed<<4)|code}
  values:=[8]u32{u32(out.source57),u32(out.source59),u32(out.source5d),u32(out.morale),u32(out.aux44),out.flags,u32(out.player_lookup_cached),packed}
  for value,j in values {if value!=u32le(b[1654+j*4:]) {fail(k,1654+j*4)}}
  for value,j in updates.player {if value!=b[1782+j] {fail(k,1782+j)}}
  for i in 0..<3 {
   for value,j in updates.method_players[i] {if value!=b[1862+i*80+j] {fail(k,1862+i*80+j)}}
   for value,j in updates.method_mappings[i] {if value!=b[2102+i*80+j] {fail(k,2102+i*80+j)}}
   for value,j in updates.method_state[i] {if value!=u32le(b[2342+i*16+j*4:]) {fail(k,2342+i*16+j*4)}}
   for value,j in updates.events[i] {if value!=b[2390+i*224+j] {fail(k,2390+i*224+j)}}
  }
  for value,j in updates.slot {if value!=b[3062+j] {fail(k,3062+j)}}
  q:=[4]u32{updates.position,updates.unread,updates.counter,updates.method_count}
  for value,j in q {if value!=u32le(b[3285+j*4:]) {fail(k,3285+j*4)}}
  draws+=int(out.trace.count);removed+=int(out.removed_count)
 }
 fmt.printf("cases=%d mismatches=0 draws=%d removed_flags=%d\n",checked,draws,removed)
}
