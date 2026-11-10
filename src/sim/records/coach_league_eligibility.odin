package records

//0048F150,007E6F20,005C6710. Raw value inputs; the standings lookup/sort
// remains unsupported when the reached league actually has a statistics object.
Coach_League_Members :: struct {record:[181]u8,members:[]u8}
Coach_League_Eligibility_Input :: struct {
 special_manager,secondary_manager,competition_present:bool,
 competition,secondary_competition,club:u32,
 competition_id,competition_count:i32,
 special_ids:[6]i32,
 league:[181]u8,
 children:[]Coach_League_Members,
 members:[]u8,
}
coach_league_eligibility :: proc(input:Coach_League_Eligibility_Input)->(eligible,ok:bool){
 i:=input
 if !i.special_manager{return false,true}
 if i.competition_present{for id in i.special_ids{if id==i.competition_id{return false,true}}}
 if !i.secondary_manager{return false,true}
 if !i.competition_present{return false,false}
 if i.competition==i.secondary_competition||i.competition_id>=i.competition_count-127{return false,true}
 if i8(i.league[0x44])!= -1{return true,true}
 if coach_league_u32(i.league[:],8)!=0{return false,false}
 last:=int(i8(i.league[0x30]))
 if last< -1{return true,true}
 if last>=len(i.children)&&last>=0{return false,false}
 for slot:=last;slot>= -1;slot-=1{
  record:=i.league;members:=i.members
  if slot>=0{record=i.children[slot].record;members=i.children[slot].members}
  count:=int(i16(u16(record[0x3E])|u16(record[0x3F])<<8));kind:=record[0x43]
  stride:=0;pointer:=u32(0)
  if kind==1{stride=6;pointer=coach_league_u32(record[:],0xA7)}else if kind==2{stride=59;pointer=coach_league_u32(record[:],0xB1)}else{continue}
  if pointer==0||count<=0{continue}
  if count>len(members)/stride{return false,false}
  for j in 0..<count{row:=members[j*stride:][:stride];if coach_league_u32(row,0)!=i.club{continue}
   if kind==1{return true,true}
   switch i8(row[0x37]){case -2,7,6,5:return false,true}
   return row[0x39]!=row[0x3A],true
  }
 }
 return true,true
}

@(private)
coach_league_u32 :: proc(b:[]u8,at:int)->u32{return u32(b[at])|u32(b[at+1])<<8|u32(b[at+2])<<16|u32(b[at+3])<<24}
