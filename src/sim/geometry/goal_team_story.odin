package geometry

Goal_Team_Story_Input :: struct {
 code:u32,club_id:i32,current:[8]u8,registry:[][23]u8,
 players:[20][446]u8,
}
// Reached00757DA0 queries and the signed active-player rating reductions in
//006D4B70. Qualification is resolved separately from raw league inputs.
goal_team_story :: proc(input:Goal_Team_Story_Input)->(value:bool,queries:u32){
 i:=input;actor:=Commentary_Actor_Input{parent_id=i.club_id,registry=i.registry}
 result:Commentary_Actor_Result
 threshold:=actor_subtract_date(i.current,10)
 if i.code==0x21A4||i.code==0x21A8{threshold=actor_subtract_date(i.current,30)}
 total,count:=i32(0),i32(0)
 for p in i.players{if i8(p[0x19])<0{total+=i32(choice_i16(p,0x35));count+=1}}
 average:=i16(0);if count>0{average=i16(total/count)}
 switch i.code{
 case 0x21A3:
  kinds:=[3]i16{0x61,0x62,0x63};for kind,j in kinds{
   found:=actor_query(&actor,&result,kind,threshold)
   if found&&count>0&&i32(average)>8000-i32(j)*250{return true,result.queries}
  }
 case 0x21A4:
  found:=actor_query(&actor,&result,0x5C,threshold);value=found&&count>0&&average>7500
 case 0x21A8:
  found:=actor_query(&actor,&result,0x5C,threshold);value=found&&(count==0||average<6700)
 case 0x21A5:
  found:=actor_query(&actor,&result,0x5F,threshold);value=found&&count>0&&average>7500
 case 0x21A6:
  found:=actor_query(&actor,&result,0x3F,threshold);value=found&&(count==0||average<6700)
 case 0x21A7:
  kinds:=[4]i16{0x61,0x62,0x41,0x63}
  for kind in kinds{if actor_query(&actor,&result,kind,threshold){value=count==0||average<6700;break}}
 case 0x21A9:
  kinds:=[2]i16{0x5F,0x40};for kind in kinds{if actor_query(&actor,&result,kind,threshold){value=count==0||average<6700;break}}
 case 0x21AA:
  kinds:=[2]i16{0x3F,0x60};for kind in kinds{if actor_query(&actor,&result,kind,threshold){value=count>0&&average>7000;break}}
 }
 return value,result.queries
}
