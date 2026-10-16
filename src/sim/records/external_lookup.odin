package records

// Normalized pointer identities are array indices; competition=-1 is null.
External_Club :: struct {id,parent_id:i32,competition:i32}
External_Competition :: struct {year:i32,has_owner:bool,owner_score:i32}
External_Input :: struct {
 clubs:[]External_Club,
 competitions:[]External_Competition,
 availability:[][2]u8, // B63C98, fields +9A05/+9A06 by calendar index
 generated:[]u32, // 0053B3D0 array: original index -> club identity
 entries:[][2]i32, // manager+601, original stride 145 and fields +56/+5A
 record_count:u32, // AE23BC records, original stride 110
 base_count,generated_count,year:i32,
 subject:u32,selector:i8,mode:i32,
}
External_Result :: struct {eligible:bool,index:i32,token:u32}
// Complete reached closure, excluding diagnostics, malformed pointers/cycles,
// and other argument modes of 00600A50. No caller supplies a computed index.
external_lookup :: proc(input:External_Input)->(out:External_Result,ok:bool) {
 if input.base_count<0 || input.base_count>1000000 || input.generated_count<0 || input.generated_count>input.base_count/2 || input.year< -1000000 || input.year>1000000 || input.subject>=u32(len(input.clubs)) || input.selector<0 || input.selector>1 {return {},false}
 cursor:=input.subject;competition:i32= -1;initial:=true;visits:=0
 for {
  if cursor>=u32(len(input.clubs)) || visits>=len(input.clubs) {return {},false};visits+=1
  club:=input.clubs[cursor]
  if club.id< -1 || club.id>1000000 || club.parent_id< -1000000 || club.parent_id>1000000 || club.competition< -1 || club.competition>=i32(len(input.competitions)) {return {},false}
  if competition== -1 {competition=club.competition}
  if club.competition!= -1 && club.competition==competition {
   c:=input.competitions[competition]
   if c.year< -1000000 || c.year>1000000 {return {},false}
   if c.year>=input.year-16 {
    if initial {out.eligible=true;break}
    idx:=c.year-input.year+16
    // This is the original availability-table bounds check.
    if idx<0 || idx>=i32(len(input.availability)) {return {},false}
    available:=input.availability[idx][0]!=0
    if club.id>=input.base_count-2*input.generated_count {available=input.availability[idx][1]!=0 && (!c.has_owner || c.owner_score>=400)}
    if available {out.eligible=true;break}
   }
  }
  if club.id<input.base_count-input.generated_count {break}
  index:=club.parent_id-2*input.generated_count+input.base_count
  if index<0 || index>=i32(len(input.generated)) {return {},false}
  cursor=input.generated[index];initial=false
 }
 root:=input.clubs[input.subject];out.index=root.id
 if out.eligible && input.mode!=0 {
  if root.id>=input.base_count-input.generated_count {out.index= -1;return out,true}
  if root.competition<0 {return {},false}
  c:=input.competitions[root.competition]
  out.index=input.base_count+input.year-c.year-1
  if root.id>=input.base_count-2*input.generated_count {out.index+=16}
  if out.index<0 || out.index>=input.base_count+32 {return {},false}
 }
 if out.index== -1 {return out,true}
 if out.index<0 || out.index>=i32(len(input.entries)) {return {},false}
 record:=input.entries[out.index][input.selector]
 if record<0 {return out,true}
 if u32(record)>=input.record_count {return {},false}
 out.token=u32(record)+1
 return out,true
}
