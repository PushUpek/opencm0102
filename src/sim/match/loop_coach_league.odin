package match
import rec "../records"

// Input-only116 graph for006E1318. Missing raw context stays a boundary.
loop_coach_league :: proc(s:^Match_State,club:u32)->(bool,bool){
 a:=s.fixture.arena[:]
 if read_u32(a,0xFF324)<116||read_u32(a,0xFF828)!=0x3145474C{return false,false}
 i:=rec.Coach_League_Eligibility_Input{special_manager=read_u32(a,0xFF82C)!=0,secondary_manager=read_u32(a,0xFF830)!=0,competition=read_u32(a,0xFF834),competition_present=read_u32(a,0xFF834)!=0,
  secondary_competition=read_u32(a,0xFF838),competition_id=read_i32(a,0xFF83C),competition_count=read_i32(a,0xFF840),club=club}
 for j in 0..<6{i.special_ids[j]=read_i32(a,0xFF844+j*4)}
 league,ok:=loop_record(a,read_u32(a,0xFF85C),181);if !ok{return false,false};copy(i.league[:],league)
 count:=int(read_u32(a,0xFF864));if count>128{return false,false}
 children:[128]rec.Coach_League_Members;tokens:[]u8
 if count>0{tokens,ok=loop_record(a,read_u32(a,0xFF860),count*4);if !ok{return false,false}}
 for j in 0..<count{
  row,found:=loop_record(a,read_u32(tokens,j*4),181);if !found{return false,false};copy(children[j].record[:],row)
  members,valid:=loop_coach_league_members(a,row);if !valid{return false,false};children[j].members=members
 }
 i.children=children[:count];i.members,ok=loop_coach_league_members(a,league);if !ok{return false,false}
 standings_rows:[128*0x76]u8
 if read_u32(a,0xFF324)>=140&&read_u32(league,8)!=0{
  if read_u32(a,0xFF700)!=0x314D4F44||read_u32(league,8)!=read_u32(a,0xFF70C){return false,false}
  stats,found:=loop_record(a,read_u32(league,8),0x56A);if !found{return false,false}
  n:=int(read_u32(stats,0x14));if n>128||n!=int(read_u32(a,0xFF710)){return false,false}
  copy(i.standings[:],stats);i.standings_present=true
  for j in 0..<n{
   row,valid:=loop_record(a,read_u32(a,0xFF718+j*4),0x76);if !valid{return false,false}
   copy(standings_rows[j*0x76:][:0x76],row)
  }
  i.standings_rows=standings_rows[:n*0x76]
  own,valid:=loop_record(a,club,4);if !valid{return false,false};i.club_id=read_i32(own,0)
 }
 return rec.coach_league_eligibility(i)
}
@(private)
loop_coach_league_members :: proc(a,row:[]u8)->([]u8,bool){
 kind:=row[0x43];count:=int(i16(read_u16(row,0x3E)));if kind!=1&&kind!=2||count<=0{return nil,true}
 if count>512{return nil,false};field,stride:=0xA7,6;if kind==2{field=0xB1;stride=59}
 token:=read_u32(row,field);if token==0{return nil,true}
 return loop_record(a,token,count*stride)
}
