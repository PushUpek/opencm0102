package records

// 00600A50(club,0,fixture_byte,0,0), followed by 006D42A0.
// Pointer identities and raw tables use the same normalization as external_lookup.
Decision_Eligibility_Input :: struct {
 graph: External_Input,
 calendar_blocks: [][2]u32, // raw dwords +9ACE and +9A01
 calendar_unknown: bool, // Missing capture, distinct from a known empty table.
 side: u8,
 fixture_type,fixture_byte: u8,
 side_state: [2]u8,
 side_flags: [2]u32,
}
decision_eligible :: proc(input:Decision_Eligibility_Input,calendar_required:^bool=nil)->(eligible:bool,ok:bool) {
 if calendar_required!=nil{calendar_required^=false}
 g:=input.graph
 if g.base_count<0 || g.base_count>1000000 || g.generated_count<0 || g.generated_count>g.base_count/2 || g.year< -1000000 || g.year>1000000 || g.subject>=u32(len(g.clubs)) {return false,false}
 cursor:=g.subject;competition:i32= -1;skip_availability:=input.fixture_byte!=0;visits:=0
 for {
  if cursor>=u32(len(g.clubs)) || visits>=len(g.clubs) {return false,false};visits+=1
  club:=g.clubs[cursor]
  if club.id< -1 || club.id>1000000 || club.parent_id< -1000000 || club.parent_id>1000000 || club.competition< -1 || club.competition>=i32(len(g.competitions)) {return false,false}
  if competition== -1 {competition=club.competition}
  if competition!= -1 && club.competition==competition {
   c:=g.competitions[competition]
   if c.year< -1000000 || c.year>1000000 {return false,false}
   if c.year>=g.year-16 {
    idx:=c.year-g.year+16
    // 005FE040 diagnoses out-of-range calendar entries; do not substitute zero.
    if idx<0 || idx>=i32(len(input.calendar_blocks)) {
     // Only a missing table at a valid captured leaf can leave two possible
     // boolean outcomes. Invalid indices/graphs and parent traversal stay errors.
     if calendar_required!=nil&&input.calendar_unknown&&len(input.calendar_blocks)==0&&visits==1&&
        idx>=0&&idx<i32(len(g.availability))&&club.id<g.base_count-g.generated_count {
      calendar_required^=true
     }
     return false,false
    }
    blocks:=input.calendar_blocks[idx]
    if blocks[0]==0 && blocks[1]==0 {
     if skip_availability {return true,true}
     if idx>=i32(len(g.availability)) {return false,false}
     available:=g.availability[idx][0]!=0
     if club.id>=g.base_count-2*g.generated_count {available=g.availability[idx][1]!=0 && (!c.has_owner || c.owner_score>=400)}
     if available {return true,true}
    }
   }
  }
  if club.id<g.base_count-g.generated_count {return false,true}
  index:=club.parent_id-2*g.generated_count+g.base_count
  if index<0 || index>=i32(len(g.generated)) {return false,false}
  cursor=g.generated[index]
  // Original ESI retains competition; fixture byte is cleared on parent walk.
  skip_availability=false
 }
}
decision_fixture_gate :: proc(input:Decision_Eligibility_Input)->(allowed:bool,ok:bool) {
 if input.side>1 {return false,false}
 if input.fixture_type==1 || input.fixture_type==9 {return false,true}
 calendar_required:bool
 eligible,valid:=decision_eligible(input,&calendar_required)
 if !valid {
  if calendar_required {
   yes:=input.side_flags[input.side]&0x4000!=0
   state:=input.side_state[input.side];no:=state==3||state==4
   if yes==no{return yes,true}
  }
  return false,false
 }
 if eligible {return input.side_flags[input.side]&0x4000!=0,true}
 state:=input.side_state[input.side]
 return state==3 || state==4,true
}
