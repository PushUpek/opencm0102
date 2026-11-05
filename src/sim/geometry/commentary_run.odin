package geometry
import r "../random"

Commentary_Dictionary :: struct {definitions:[677]Commentary_Definition,weights:[677][]i16}
Commentary_Message :: struct {code:i16,player,side,other,other_side:u8,extra:u32}
Commentary_Actor_Context :: struct {actors:[40]Commentary_Actor_Input,marks:[2][677]u32}
Commentary_Run_Input :: struct {
 queue:Commentary_Queue_Input,message:Commentary_Message,dictionary:^Commentary_Dictionary,
 x,y:i8,match_side:u8,weather:u32,pitch:u8,timed_minute:i16,timed_side:u8,
 replay:^Commentary_Replay_Input,actor_context:^Commentary_Actor_Context,
}
Commentary_Run_Result :: struct {
 queue:[0x2d6c]u8,random:r.State,draws:[dynamic]r.Draw_Record,
 entries:[dynamic]Commentary_Message,marks:[dynamic]u32,codes:[dynamic]i16,calls,rollbacks,replays,actor_calls,actor_queries:u32,boundary:u32,
}
@(private)
commentary_run_inner :: proc(i:^Commentary_Run_Input,o:^Commentary_Run_Result,m:Commentary_Message,kinds:^([677]u8),table:[]i32,depth:int)->bool {
 if depth>=64{return false};o.calls+=1;append(&o.entries,m)
 if i8(m.side)<0||i8(m.side)>1||i8(m.other_side)< -1||i8(m.other_side)>1||m.code<0x1f40||m.code>=0x21e5{return true}
 incoming:[14]u8;commentary_put(incoming[:],0,m.code);incoming[5]=m.player;incoming[6]=m.side;incoming[7]=m.other;incoming[8]=m.other_side;event_put32(incoming[:],9,m.extra);incoming[13]=255
 message:=m
 if i.queue.match_mode!=2 {
  index:=int(commentary_word(o.queue[:],8));if index<0||index>11{return false};at:=0x30+((index+11)%12)*14;previous:[14]u8;copy(previous[:],o.queue[at:at+14])
  f,ok:=commentary_filter({incoming=incoming,previous=previous,match_present=true,match_side=i.match_side,x=i.x,y=i.y,write_index=i16(index),history_count=commentary_word(o.queue[:],6),random=o.random,precision=i.queue.precision},table);if !ok{return false}
  copy(o.queue[at:at+14],f.previous[:]);incoming=f.incoming;o.random=f.random;append(&o.draws,..f.draws.records[:f.draws.count])
  message.player=incoming[5];message.side=incoming[6];message.other=incoming[7];message.other_side=incoming[8];message.extra=choice_u32_from_slice(incoming[:],9)
  if f.value>0 {
   index=(index+11)%12;commentary_put(o.queue[:],8,i16(index));history:=int(commentary_word(o.queue[:],6));if history<0||history>700{return false}
   if history>0&&commentary_word(o.queue[:],0x712+history*14)==commentary_word(o.queue[:],0x30+index*14){commentary_put(o.queue[:],6,i16(history-1))}
   o.rollbacks+=1;message.code=f.value;return commentary_run_inner(i,o,message,kinds,table,depth+1)
  }
  if f.value<0{message.code= -f.value}
 }
 // 006D7067 receives the incoming record, not the negative filter return.
 // Its returned code replaces EBP even when the weather helper leaves that record unchanged.
 if i.queue.fixture_filter {
  w,ok:=commentary_weather({code=commentary_word(incoming[:],0),weather=i.weather,pitch=i.pitch,random=o.random,precision=i.queue.precision},table);if !ok{return false};o.random=w.random;message.code=w.code;append(&o.draws,..w.draws.records[:w.draws.count])
 }
 if message.code<0x1f40||message.code>=0x21e5{return false}
 code_index:=int(message.code)-0x1f40;stage_input:=i.queue;stage_input.queue=o.queue;stage_input.code=message.code;stage_input.player=message.player;stage_input.side=message.side;stage_input.other=message.other;stage_input.other_side=message.other_side;stage_input.extra=message.extra;stage_input.definition=i.dictionary.definitions[code_index];stage_input.kinds=kinds^;stage_input.random=o.random
 snapshot_index:=int(commentary_word(o.queue[:],8));if i32(choice_u32_from_slice(o.queue[:],0x2d68))!=i32(i.queue.period){snapshot_index=0}
 q,ok:=commentary_queue_stage(stage_input,table,i.dictionary.weights[code_index]);if !ok{return false}
 o.queue=q.queue;o.random=q.random;append(&o.draws,..q.draws.records[:q.draws.count]);if q.marked{append(&o.marks,q.mark_offset);append(&o.codes,message.code)}
 if q.marked&&o.queue[3]!=0 {
  if i.replay==nil{return false};replay_input:=i.replay^;replay_input.random=o.random;replay_input.precision=i.queue.precision
  at:=0xd8+snapshot_index*134;copy(replay_input.snapshot[:],o.queue[at:at+134]);replay,valid:=commentary_replay(replay_input,table);if !valid{return false}
  copy(o.queue[at:at+134],replay.snapshot[:]);o.random=replay.random;append(&o.draws,..replay.draws[:]);delete(replay.draws);o.replays+=1
 }
 if !q.finished{return true}
 // Compatibility boundary is retained only when raw actor context is absent.
 if message.code==0x2153{
  if i.actor_context==nil{o.boundary=0x6d7649;return true}
  if message.side>1||message.player>=20{return false};index:=int(message.side)*20+int(message.player)
  actor_codes:=[2]i16{0x219f,0x21a0};for code in actor_codes{
   a:=i.actor_context.actors[index];a.code=code;a.clock=i.queue.clock;a.random=o.random;a.precision=i.queue.precision;a.marked=i.actor_context.marks[message.side][int(code)-0x1f40]
   off:=u32(4*(int(code)+1000*int(message.side))-0x7ae2);for mark in o.marks{if mark==off{a.marked=1}}
   actor,valid:=commentary_actor(a,table);if !valid{return false};o.random=actor.random;append(&o.draws,..actor.draws.records[:actor.draws.count]);o.actor_calls+=1;o.actor_queries+=actor.queries
   if actor.value{next:=Commentary_Message{code=code,player=message.player,side=message.side,other=255,other_side=255};if !commentary_run_inner(i,o,next,kinds,table,depth+1){return false};break}
  }
 }
 if message.code==0x21bf||message.code==0x21c0{return true}
 if o.queue[5]==0||o.queue[4]==0||commentary_word(o.queue[:],10)!=commentary_word(o.queue[:],8){return true}
 code:=message.code
 if code>0x1f86&&code<0x1fbe{return true}
 next:=i16(0);timed:=false
 if code>0x2021&&code<0x20d0||code==0x213e||code==0x2147||code==0x1f46||code==0x1f47{next=0x21c0;timed=true}
 if code==0x2130||code==0x2131||code==0x1f75||code==0x1f79{next=0x21bf}
 if next==0{return true}
 m2:=Commentary_Message{code=next,player=message.player,side=message.side,other=255,other_side=255,extra=0}
 if timed&&i.timed_minute==i.queue.clock/11{m2.code=0x21e3;m2.player=255;m2.side=u8(i.timed_side==0)}
 return commentary_run_inner(i,o,m2,kinds,table,depth+1)
}
// Entire006D6F70 composition except explicit actor2153 boundary and diagnostic
// replay inputs. All dynamic outputs belong to the caller and must be deleted.
commentary_run :: proc(input:Commentary_Run_Input,table:[]i32)->(o:Commentary_Run_Result,ok:bool){
 i:=input
 if i.dictionary==nil||!r.valid(i.queue.random,table,i.queue.precision){return {},false}
 o.queue=i.queue.queue;o.random=i.queue.random;kinds:[677]u8;for &x,j in kinds{x=i.dictionary.definitions[j].kind}
 ok=commentary_run_inner(&i,&o,i.message,&kinds,table,0)
 if !ok{delete(o.draws);delete(o.marks);delete(o.codes);delete(o.entries);return {},false}
 return
}
