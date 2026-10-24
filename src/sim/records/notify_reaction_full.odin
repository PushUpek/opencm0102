package records
import rng "../random"

Notify_Reaction_Updates :: struct {
 player,mapping:[80]u8,slot:[223]u8,
 gate_flags:u8,gate_cursor,cache_token,method_count,event_calls:u32,
 position,unread,counter:u32,
 method_players:[3][80]u8,method_mappings:[3][80]u8,
 method_state:[3][4]u32,events:[3][224]u8,
}
// Full81 mask-removal callbacks use player_update_full. The final reaction
// notification remains a prepared payload boundary; nestedBC0 events may queue.
notify_reaction_81_full :: proc(input:Notify_Active_Input,frame:Player_Update_Full_Input,state:^rng.State,table:[]i32)->(out:Notify_Active_Result,updates:Notify_Reaction_Updates,ok:bool){
 ctx:=frame
 ctx.event.source_id=input.message.source_id;ctx.event.name_values=input.message.names;ctx.event.date=input.message.current;ctx.event.date_flag=input.message.global_flag;ctx.event.count=frame.count
 updates.player=frame.player;updates.mapping=frame.mapping;updates.gate_flags=frame.gate.flags;updates.gate_cursor=frame.gate.cursor
 updates.slot=frame.destination;updates.position=frame.position;updates.unread=frame.unread;updates.counter=frame.counter
 if !frame.source61_present || frame.mapped_index<0 || frame.mapped_index>=8 || event_load_u32(updates.player[:],0)!=input.message.source_id {return out,updates,false}
 for j in 0..<79 {if frame.mapping[j]!=input.mapping_row[j] {return out,updates,false}}
 if event_load_u32(updates.player[:],0x45)!=input.flags || updates.player[0x44]!=input.morale {return out,updates,false}
 if u8(input.message.kind)!=81 || u8(input.message.route)==0 {return out,updates,false}
 out.source57=input.source57;out.source59=input.source59;out.source5d=input.source5d
 out.morale=input.morale;out.aux44=input.aux44;if input.player_is_aux {out.aux44=out.morale}
 out.flags=input.flags;out.source_rel=input.source_rel;out.mapping_row=input.mapping_row
 base:=input.message;base.kind=0
 out.message,ok=notify_message_payload(base);if !ok {return out,updates,false};recovery_put32(out.message[9:],81)
 _,ok=notify_active_draw(&out,state,table,32000,0x63101e);if !ok {return out,updates,false}
 changed:=false
 masks:=[3]u32{0x20000,0x20,0x40}
 sites:=[3][2]u32{{0x631073,0x63107c},{0x6310a5,0x6310ae},{0x6310d4,0x6310dd}}
 for mask,j in masks {
  if out.flags&mask==0 {continue}
  first,first_ok:=notify_active_draw(&out,state,table,i32(i8(input.source5b)),sites[j][0])
  second,second_ok:=notify_active_draw(&out,state,table,25,sites[j][1])
  if !first_ok || !second_ok {return out,updates,false}
  if first>second {
   out.removed[out.removed_count]=mask;out.removed_count+=1;changed=true;out.player_lookup_cached=true
   ctx.player=updates.player;ctx.resolved_player=updates.player;ctx.mapping=updates.mapping
   ctx.gate.flags=updates.gate_flags;ctx.gate.cursor=updates.gate_cursor
   ctx.position=updates.position;ctx.unread=updates.unread;ctx.counter=updates.counter
   ctx.source57=out.source57;ctx.source59=out.source59;ctx.source5d=out.source5d;ctx.source5b=input.source5b;ctx.aux_word=input.aux_word
   ctx.method=true;ctx.mask=mask
   full,full_ok:=player_update_full(ctx);if !full_ok || updates.method_count>=3 {return out,updates,false}
   j:=int(updates.method_count);updates.method_count+=1
   updates.player=full.player;updates.mapping=full.mapping;updates.gate_flags=full.gate_flags;updates.gate_cursor=full.gate_cursor;updates.cache_token=full.cache_token
   updates.method_players[j]=full.player;updates.method_mappings[j]=full.mapping
   updates.method_state[j]={u32(full.gate_flags),full.gate_cursor,full.cache_token,full.event_calls}
   updates.events[j]=full.event;updates.event_calls+=full.event_calls
   if full.queue.copied {updates.slot=full.queue.slot}
   updates.position=full.queue.next;updates.unread=full.queue.unread;updates.counter=full.queue.counter
   out.flags=event_load_u32(updates.player[:],0x45);out.morale=updates.player[0x44]
   if input.player_is_aux {out.aux44=out.morale}
   for b,i in full.mapping {if i<79 {out.mapping_row[i]=b}}

  }
 }
 improve:=changed
 if !changed {
  value,value_ok:=notify_active_draw(&out,state,table,i32(i8(input.source5b)),0x631107)
  if !value_ok {return out,updates,false};improve=value!=0
 }
 if improve {v:=i32(i8(out.morale))+15;if v>100 {v=100};if v< -100 {v= -100};out.morale=u8(i8(v))}
 reaction:u32=0
 if changed {
  reaction=2
  if input.manager_present {
   out.helper_trace=1;found:=false
   if input.manager_rel_present {for j in 3..<6 {if input.manager_rel[j]==1 {found=true}}}
   if found {
    out.helper_trace=0x12
    if input.source_rel_present {for j in 3..<6 {if out.source_rel[j]==2 {out.source_rel[j]=0;break}}}
   }
   value,value_ok:=notify_active_draw(&out,state,table,i32(i8(input.source59)),0x631178)
   if !value_ok {return out,updates,false}
   if value>5 {
    out.helper_trace=(out.helper_trace<<4)|3
    if input.source_rel_present {
     done:=false
     for j in 0..<3 {if out.source_rel[j]==2 {done=true}}
     if !done {for j in 3..<6 {if out.source_rel[j]==2 {out.source_rel[j]=0;done=true;break}}}
     if !done {for j in 0..<3 {if out.source_rel[j]==0 {out.source_rel[j]=2;done=true;break}}}
     if !done {
      choice,choice_ok:=notify_active_draw(&out,state,table,3,0x547ab2)
      if !choice_ok {return out,updates,false}
      if choice>=0 && choice<3 {out.source_rel[int(choice)]=2}
     }
    }
   }
  }
 }
 bound:=i32(i8(input.source5b))+i32(i8(input.source59))
 if i16(input.aux_word)>7250 {bound-=5}
 first,first_ok:=notify_active_draw(&out,state,table,bound,0x6311fb)
 second,second_ok:=notify_active_draw(&out,state,table,20,0x631204)
 if !first_ok || !second_ok {return out,updates,false}
 if input.player_is_aux {out.aux44=out.morale}
 if first<second {
  choice,choice_ok:=notify_active_draw(&out,state,table,4,0x631216)
  if !choice_ok {return out,updates,false}
  if choice==0 || choice==1 {if i8(out.source57)<20 {out.source57+=1}}
  if choice!=1 {
   if i8(out.source5d)>1 {out.source5d-=1}
   if i8(out.aux44)>1 {out.aux44-=1}
  }
  if choice==0 || choice==1 {if i8(out.source59)>1 {out.source59-=1}}
 }
 if input.player_is_aux {out.morale=out.aux44}
 updates.player[0x44]=out.morale
 recovery_put32(out.message[41:],reaction);recovery_put32(out.message[45:],1)
 return out,updates,true
}
