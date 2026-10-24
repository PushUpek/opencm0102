package records
import rng "../random"

Parent_Event_Club_Input :: struct {
 club_present:bool,manager,boss:u32,manager_id:i32,
 roster:[50]u32,attrs:[8][2]i8,
 // Identity tokens1..8, source=1. Zero relation-map entry means absent;
 // equal nonzero entries alias the same six-slot relation block.
 relation_map:[8]u32,relations:[8][6]u32,
}
Parent_Event_Club_Draw :: struct {site:u32,bound,result:i32,before,after:u32}
Parent_Event_Club_Call :: struct {site,first,second:u32}
Parent_Event_Club_Result :: struct {
 relations:[8][6]u32,draws:[160]Parent_Event_Club_Draw,calls:[53]Parent_Event_Club_Call,
 draw_count,call_count,policy_count,policy_result:u32,
}
parent_event_club_draw :: proc(out:^Parent_Event_Club_Result,state:^rng.State,table:[]i32,site:u32,bound:i32)->(value:i32,ok:bool){
 if out.draw_count>=160 {return 0,false}
 before:=u32(state.index);value,ok=rng.bounded(state,table,bound,.Bits_53)
 if !ok {return 0,false}
 out.draws[out.draw_count]={site,bound,value,before,u32(state.index)};out.draw_count+=1
 return value,true
}
parent_event_club_insert :: proc(input:Parent_Event_Club_Input,out:^Parent_Event_Club_Result,state:^rng.State,table:[]i32,site,first,second:u32)->bool{
 if out.call_count>=53 {return false}
 out.calls[out.call_count]={site,first,second};out.call_count+=1
 if first==second || first==0 || second==0 {return true}
 slot:=input.relation_map[first-1];if slot==0 {return true}
 block:=&out.relations[slot-1]
 for j in 3..<6 {if block[j]==second {return true}}
 for j in 0..<3 {if block[j]==second {block[j]=0;return true}}
 for j in 3..<6 {if block[j]==0 {block[j]=second;return true}}
 choice,ok:=parent_event_club_draw(out,state,table,0x547b9a,3);if !ok {return false}
 block[3+choice]=second
 return true
}
// Original41994E..4199FB only. Original600A50 arguments are(club,1,1,0,0),
// unlike expiry's(club,0,1,0,0). Club ID0, count32, partitions8/32;
// manager ID15/16 or source ID0. Parent traversal and dates are excluded.
parent_event_club :: proc(input:Parent_Event_Club_Input,state:^rng.State,table:[]i32)->(out:Parent_Event_Club_Result,ok:bool){
 out.relations=input.relations
 if input.manager>2 || input.boss>8 || (input.manager_id!=15 && input.manager_id!=16) {return out,false}
 for t in input.roster {if t>8 {return out,false}}
 for slot in input.relation_map {if slot>8 {return out,false}}
 if !input.club_present {return out,true}
 if !parent_event_club_insert(input,&out,state,table,0x419963,1,input.manager) {return out,false}
 out.policy_count=1;out.policy_result=u32(input.manager==2 && input.manager_id>=16)
 if out.policy_result==0 {if !parent_event_club_insert(input,&out,state,table,0x41998d,input.manager,1) {return out,false}}
 for token in input.roster {
  if token==0 || token==1 {continue}
  first,first_ok:=parent_event_club_draw(&out,state,table,0x4199ae,i32(input.attrs[token-1][0]));if !first_ok {return out,false}
  if first==0 {continue}
  second,second_ok:=parent_event_club_draw(&out,state,table,0x4199bf,i32(input.attrs[token-1][1]));if !second_ok {return out,false}
  if second==0 {if !parent_event_club_insert(input,&out,state,table,0x4199cf,token,1) {return out,false}}
 }
 if !parent_event_club_insert(input,&out,state,table,0x4199ef,input.boss,1) {return out,false}
 return out,true
}
