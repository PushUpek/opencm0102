package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
put :: proc(b:[]u8,offset:int,value:u32){for j in 0..<4 {b[offset+j]=u8(value>>u32(j*8))}}
fail :: proc(k,j:int){fmt.eprintf("player event post mismatch case=%d field=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+10240*1329 || u32le(raw)!=0x31505150 || u32le(raw[4:])!=10240 || u32le(raw[8:])!=1329 {os.exit(2)}
 events,recursive:int
 for k in 0..<10240 {
  b:=raw[12+k*1329:];v:[32]u32;for j in 0..<32 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/1024) {fail(k,0)}
  event_input:r.Player_Update_Event_Input
  event_input.source_id=v[2];event_input.club_id=v[3];event_input.name_values={v[4],v[5],v[6]}
  if v[27]==0 {event_input.name_values[1]=v[4]};if v[27]<2 {event_input.name_values[2]=v[4]}
  event_input.prior_flags=v[7];event_input.player3f=u8(v[8]);put(event_input.date[:],0,v[9]);put(event_input.date[:],4,v[10]);event_input.date_flag=u8(v[11]);event_input.handler_present=v[12]!=0;event_input.handler_id=i32(v[2]);event_input.count=i32(v[25])
  player:[80]u8;put(player[:],0,v[2]);put(player[:],4,v[3]);put(player[:],0x45,v[14]);player[0x4e]=0x48;player[0x3d]=u8(v[15]);player[0x3e]=u8(v[16]);player[0x44]=u8(v[17]);player[0x3f]=u8(v[8])
  mapping:[80]u8;for j in 0..<79 {mapping[j]=0x69};put(mapping[:],0,v[2]);put(mapping[:],0x27,v[21]);put(mapping[:],0x37,v[22]);put(mapping[:],0x3b,v[23]);put(mapping[:],0x4b,v[24])
  previous,destination:[223]u8
  for j in 0..<223 {previous[j]=b[564+j];destination[j]=b[787+j]}
  post:r.Player_Event_Post_Input
  post.manager_flag=u32le(b[1265:]);post.global_word=u16(u32le(b[1269:]));post.secondary_kind=u8(u32le(b[1273:]));post.policy_threshold=i32(u32le(b[1277:]))
  post.secondary_club_id=(v[3]+1)%4
  after:r.Player_Event_Post_Result
  queue:r.Notify_Queue_Result
  expected_event:[224]u8;ok:bool
  count,cleanup:u32;order:[7]u32;flag:u32=0x29
  if v[26]!=0 {flag=0x69}
  if v[13]!=0 {
   input:r.Player_Update_Record_Miss_Input
   input.player=player;input.mapping=mapping;input.event=event_input;input.source59=u8(v[18]);input.source5b=u8(v[19]);input.club_cf_is_source=v[12]!=0
   input.gate.source_id=v[2];input.gate.flags=u8(flag);input.gate.output_token=0;input.gate.list_present=v[26]!=0;input.gate.head=1;input.gate.nodes[0]={1,0};input.gate.rows[0]={v[2],0,3}
   out:r.Player_Update_Record_Miss_Result;out,queue,after,ok=r.player_update_record_active_post(input,post,v[20],v[29],v[28],previous,destination,0xa5);if !ok {fail(k,1)}
   player=out.player;mapping=out.mapping;expected_event=out.event;count=out.recursive_updates;cleanup=out.cleanup_calls;order=out.cleanup_order;flag=u32(out.gate.flags)
  }else {queue,after,ok=r.player_event_queue_post_existing(event_input,post,v[20],v[29],v[28],previous,destination,0xa5);if !ok {fail(k,2)};for j in 0..<223 {expected_event[j]=queue.message[j]}}
  for value,j in expected_event {if value!=b[128+j] {fail(k,128+j)}}
  for value,j in player {if value!=b[352+j] {fail(k,352+j)}}
  for value,j in mapping {if value!=b[432+j] {fail(k,432+j)}}
  expected:=[13]u32{1,7,count,cleanup,flag,v[13],order[0],order[1],order[2],order[3],order[4],order[5],order[6]}
  for value,j in expected {if value!=u32le(b[512+j*4:]) {fail(k,512+j*4)}}
  for value,j in queue.slot {if value!=b[1010+j] {fail(k,1010+j)}}
  expected_queue:=[8]u32{v[30]+queue.next,queue.unread,queue.counter,v[30],300,v[2],u32le(queue.message[214:]),u32le(queue.message[218:])}
  for value,j in expected_queue {if value!=u32le(b[1233+j*4:]) {fail(k,1233+j*4)}}
  post_values:=[12]u32{after.calls,after.render_calls,after.policy_calls,u32(after.text_head),after.club_tokens[0],after.club_tokens[1],after.policy_values[0],after.policy_values[1],after.renderer_results[0],after.renderer_results[1],post.manager_flag,u32(post.global_word)}
  for value,j in post_values {if value!=u32le(b[1281+j*4:]) {fail(k,1281+j*4)}}
  events+=1;recursive+=int(count)
 }
 // Current handler would enter785D40: reject instead of treating it as delivered.
 test:r.Player_Update_Event_Input;test.handler_present=true;test.count=100;test.handler_id=84
 _,accepted:=r.player_update_event(test);if accepted {os.exit(3)}
 fmt.printf("cases=10240 mismatches=0 events=%d recursive_updates=%d\n",events,recursive)
}
