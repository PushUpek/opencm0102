package records
import rng "../random"
Parent_Event_List_Node :: struct {payload:[12]u8,next,previous:u32}
Parent_Event_List :: struct {nodes:[4]Parent_Event_List_Node,count:u16,head,tail,cursor:u32}
Parent_Event_Registered_Input :: struct {
 combined:Parent_Event_Combined_Input,
 current_date,scratch:Parent_Date,
 mode:i8,explicit_club:u32,date_flag:u8,
 list:Parent_Event_List,fail_node_allocation:bool,
}
Parent_Event_Registered_Result :: struct {
 combined:Parent_Event_Combined_Result,list:Parent_Event_List,
 allocation_sizes:[2]u32,allocation_count:u32,
 // count, effective club token(0/1/2), route, extra duration, source token.
 followup:[5]u32,date:Parent_Date_Helper_Result,
}
// Full419840 body through a capture boundary at419AD0. Native allocator and
// atexit registration are adapter boundaries; payload allocation succeeds.
parent_event_registered :: proc(input:Parent_Event_Registered_Input,state:^rng.State,table:[]i32)->(out:Parent_Event_Registered_Result,ok:bool){
 out.list=input.list
 out.date.scratch=input.scratch;out.date.flag=input.date_flag
 if input.explicit_club>2 {return out,false}
 out.combined,ok=parent_event_combined(input.combined,state,table)
 if !ok || !out.combined.prefix.updated {return out,ok}
 if input.list.count>3 {return out,false}
 bound:i32=150;site:u32=0x419a34;offset:i32=21
 if input.mode==4 {bound=31;site=0x419a20;offset=2}
 value,draw_ok:=parent_event_club_draw(&out.combined.club,state,table,site,bound)
 if !draw_ok {return out,false};duration:=value+offset
 out.date,ok=parent_date_helper({input.current_date,input.scratch,u32(duration),input.date_flag,0});if !ok {return out,false}
 payload:[12]u8
 id:=u32(input.combined.prefix.source_id)
 for j in 0..<4 {payload[j]=u8(id>>uint(8*j))}
 packed:=u32(u16(out.date.output.day))|u32(out.date.output.year)<<16
 for j in 0..<4 {payload[4+j]=u8(packed>>uint(8*j));payload[8+j]=u8(out.date.output.leap>>uint(8*j))}
 out.allocation_count=1;out.allocation_sizes[0]=14
 if !input.fail_node_allocation {
  out.allocation_count=2;out.allocation_sizes[1]=12
  index:=int(input.list.count);token:=u32(index+1)
  out.list.nodes[index]={payload,0,out.list.tail}
  if out.list.count==0 {out.list.head=token} else {out.list.nodes[out.list.tail-1].next=token}
  out.list.tail=token;out.list.count+=1
 }
 club:=input.explicit_club;if club==0 && input.combined.club.club_present {club=1}
 route:u32=1;extra:u32=0xffff_ffff
 if input.mode==1 {route=2};if input.mode==4 {route=4;extra=u32(duration)}
 out.followup={1,club,route,extra,1}
 return out,true
}
