package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
put :: proc(b:[]u8,offset:int,value:u32){for j in 0..<4 {b[offset+j]=u8(value>>u32(j*8))}}
fail :: proc(k,j:int){fmt.eprintf("full player update mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+12800*1581 || u32le(raw)!=0x31554650 || u32le(raw[4:])!=12800 || u32le(raw[8:])!=1581 {os.exit(2)}
 events,lookups,cleanups:int
 for k in 0..<12800 {
  b:=raw[12+k*1581:];v:[32]u32;c:[16]u32
  for j in 0..<32 {v[j]=u32le(b[j*4:])};for j in 0..<16 {c[j]=u32le(b[1333+j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/256) {fail(k,0)}
  input:r.Player_Update_Full_Input
  for j in 0..<80 {input.player[j]=b[1397+j];input.resolved_player[j]=b[1477+j]}
  for j in 0..<79 {input.mapping[j]=0x69};put(input.mapping[:],0,c[3]);put(input.mapping[:],0x27,v[21]);put(input.mapping[:],0x37,v[22]);put(input.mapping[:],0x3b,v[23]);put(input.mapping[:],0x4b,v[24])
  input.count=i32(c[2]);input.mapped_index=i32(c[3]);input.source61_present=c[5]!=0;for j in 0..<4 {input.club_ids[j]=u32(j)};if c[13]!=0 {input.club_ids[v[3]]+=100}
  input.club_cf_is_source=c[6]!=0;input.club_d3_is_source=c[7]!=0
  input.source57=20;input.source59=u8(v[18]);input.source5a=20;input.source5b=u8(v[19]);input.source5d=20;input.aux_word=0x6969
  input.gate.source_id=v[2];input.gate.flags=u8(c[11]);input.gate.list_present=c[12]!=0;input.gate.head=0;if c[12]>=2 {input.gate.head=1};input.gate.cursor=c[14];input.gate.nodes[0]={1,0};input.gate.rows[0]={v[2],0,3}
  if c[12]==3 {input.gate.rows[0]={v[2]+100,0,2}};if c[12]==4 {input.gate.rows[0].kind=2}
  input.event.source_id=v[2];input.event.club_id=v[3];input.event.name_values={v[4],v[5],v[6]};input.event.prior_flags=v[7];input.event.player3f=u8(v[8])
  put(input.event.date[:],0,v[9]);put(input.event.date[:],4,v[10]);input.event.date_flag=u8(v[11]);input.event.handler_present=c[6]!=0;input.event.handler_id=i32(v[2]);input.event.count=i32(c[2])
  input.post.manager_flag=u32le(b[1269:]);input.post.global_word=u16(u32le(b[1273:]));input.post.secondary_kind=u8(u32le(b[1277:]));input.post.policy_threshold=i32(u32le(b[1281:]));input.post.secondary_club_id=(v[3]+1)%4
  input.position=v[20];input.unread=v[29];input.counter=v[28];input.initial_text=0xa5;input.method=c[1]!=0;input.mask=c[0]
  for j in 0..<223 {input.previous[j]=b[568+j];input.destination[j]=b[791+j]}
  out,ok:=r.player_update_full(input);if !ok {fail(k,1)}
  for value,j in out.event {if value!=b[128+j] {fail(k,128+j)}}
  for value,j in out.player {if value!=b[352+j] {fail(k,352+j)}}
  for value,j in out.mapping {if value!=b[432+j] {fail(k,432+j)}}
  expected:=[14]u32{out.event_calls,7*out.event_calls,out.recursive_updates+c[1],out.cleanup_calls,u32(out.gate_flags),out.cache_token,out.cleanup_order[0],out.cleanup_order[1],out.cleanup_order[2],out.cleanup_order[3],out.cleanup_order[4],out.cleanup_order[5],out.cleanup_order[6],out.cleanup_order[7]}
  for value,j in expected {if value!=u32le(b[512+j*4:]) {fail(k,512+j*4)}}
  for value,j in out.queue.slot {if value!=b[1014+j] {fail(k,1014+j)}}
  q:=[8]u32{v[30]+out.queue.next,out.queue.unread,out.queue.counter,v[30],300,v[2],u32le(out.event[214:]),u32le(out.event[218:])}
  for value,j in q {if value!=u32le(b[1237+j*4:]) {fail(k,1237+j*4)}}
  p:=[12]u32{out.post.calls,out.post.render_calls,out.post.policy_calls,u32(out.post.text_head),out.post.club_tokens[0],out.post.club_tokens[1],out.post.policy_values[0],out.post.policy_values[1],out.post.renderer_results[0],out.post.renderer_results[1],input.post.manager_flag,u32(input.post.global_word)}
  for value,j in p {if value!=u32le(b[1285+j*4:]) {fail(k,1285+j*4)}}
  prefix:=[6]u32{out.lookup_calls,out.veto_calls,u32(out.veto),out.gate_calls,u32(out.gate_found),out.gate_cursor}
  for value,j in prefix {if value!=u32le(b[1557+j*4:]) {fail(k,1557+j*4)}}
  events+=int(out.event_calls);lookups+=int(out.lookup_calls);cleanups+=int(out.cleanup_calls)
 }
 fmt.printf("cases=12800 mismatches=0 events=%d lookup_calls=%d cleanup_calls=%d\n",events,lookups,cleanups)
}
