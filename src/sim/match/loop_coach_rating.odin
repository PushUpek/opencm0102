package match
import g "../geometry"

// Decode only the opt-in115 same-entry raw graph. Returned input is sufficient
// to execute the whole supported006E2F20 path, without an original score matrix.
loop_coach_rating_input :: proc(s:^Match_State,candidate,column:int)->(i:g.Coach_Domestic_Score_Input,ok:bool){
 a:=s.fixture.arena[:];c:=&s.loop_coach
 if read_u32(a,0xFF324)<115||read_u32(a,0xFF800)!=0x31524343||candidate<0||candidate>=c.count||column<0||column>=c.positions{return i,false}
 staff_token:=c.candidates[candidate];staff,valid:=loop_record(a,staff_token,110);if !valid{return i,false}
 info,good:=loop_record(a,read_u32(staff,0x61),70);if !good{return i,false}
 team,team_ok:=loop_record(a,c.team,208);if !team_ok{return i,false}
 club_token:=read_u32(team,0x2F);club,club_ok:=loop_record(a,club_token,581);if !club_ok{return i,false}
 if read_u32(team,0x1B)!=0||read_u32(team,0x1F)!=0 {
  if read_u32(a,0xFF324)<148{return i,false}
  coach,found:=loop_record(a,read_u32(team,0x1B),110);if !found{return i,false}
  i.coach_present=true;i.coach_token=read_u32(team,0x1B);copy(i.coach[:],coach)
  if token:=read_u32(team,0x1F);token!=0{manager,found:=loop_record(a,token,34);if !found{return i,false};i.manager_present=true;copy(i.manager[:],manager)}
 }
 raw_coach,raw_manager,coach_token,coach_present,manager_present:=i.coach,i.manager,i.coach_token,i.coach_present,i.manager_present
 i=g.Coach_Domestic_Score_Input{staff_present=true,info_present=true,club_present=true,team_present=true,staff_token=staff_token,club_token=club_token,
  seed=read_u32(a,0xFF134),staff_limit=read_i32(a,0xFF174),policy=c.policy,role=c.roles[column],other_role=c.other_roles[column],options=c.options[column],slot_options=c.slot_options[column],team_options=c.team_options,
  clock=i16(read_u16(a,0x8ED0)),period=i16(read_u16(a,0x8ED4)),history_count=read_i32(a,0xFF804),database_present=read_u32(a,0xFF814)!=0,precision=s.model.precision}
 i.coach=raw_coach;i.manager=raw_manager;i.coach_token=coach_token;i.coach_present=coach_present;i.manager_present=manager_present
 copy(i.staff[:],staff);copy(i.attributes[:],info);copy(i.club[:],club);copy(i.team[:],team)
 if token:=read_u32(staff,0x39);token!=0{record,found:=loop_record(a,token,0x57);if !found{return i,false};copy(i.player_club[:],record);i.player_club_present=true}
 if token:=read_u32(club,0x53);token!=0{record,found:=loop_record(a,token,0x11D);if !found{return i,false};i.nation_present=true;i.nation11c=record[0x11C];if read_u32(a,0xFF324)>=156{i.nation76_known=true;i.nation76=record[0x76]}}
 manager,found:=loop_record(a,read_u32(a,0xFF808),52);if !found{return i,false};copy(i.history_manager[:],manager)
 table_count:=int(read_u32(a,0xFF810));if table_count<0||table_count>40{return i,false}
 rows,table_ok:=loop_record(a,read_u32(a,0xFF80C),table_count*36);if !table_ok{return i,false}
 selected:=-1;for j in 0..<table_count{if read_u32(rows,j*36)==read_u32(staff,0){if selected>=0{return i,false};selected=j}}
 if selected<0{return i,false};row:=rows[selected*36:][:36]
 if token:=read_u32(row,4);token!=0{data,found:=loop_record(a,token,79);if !found{return i,false};copy(i.database_row[:],data)
 }else if read_i32(staff,0)<i.staff_limit&&i.database_present{return i,false}
 if read_u32(a,0xFF324)>=152&&read_u32(a,0xFF8F4)==0x31534553{
  count:=int(read_u32(a,0xFF8FC));if count>40{return i,false}
  flags,known:=loop_record(a,read_u32(a,0xFF8F8),count*12);if !known{return i,false}
  for k in 0..<count{if read_u32(flags,k*12)==read_u32(staff,0){if i.season_flags_known{return i,false};i.season_flags_known=true;copy(i.season_flags[:],flags[k*12+4:][:8])}}
 }
 if read_u32(a,0xFF324)>=156&&read_u32(a,0xFF920)==0x32534553{
  count:=int(read_u32(a,0xFF928));if count>200000{return i,false}
  raw,known:=loop_record(a,read_u32(a,0xFF924),count*14);if !known{return i,false};i.season_table_known=true;i.season_table=raw
  nations:=int(read_u32(a,0xFF930));if nations>40{return i,false}
  rows,nations_known:=loop_record(a,read_u32(a,0xFF92C),nations*20);if !nations_known{return i,false}
  for j in 0..<nations{if read_u32(rows,j*20)==read_u32(staff,0){if i.nationality_primary_known{return i,false};i.nationality_primary_known=rows[j*20+18]&1!=0;i.nationality_primary7f=rows[j*20+16];i.nationality_secondary_present=rows[j*20+18]&2!=0;i.nationality_secondary7f=rows[j*20+17];i.nationality_primary_id=read_u32(rows,j*20+12);i.special_nationality_id=read_u32(a,0xFF934);i.nationality_ids_known=true}}
 }
 i.link_index=read_i32(row,8)
 if i.link_index>=0{data,found:=loop_record(a,read_u32(row,12),80);if !found{return i,false};copy(i.link[:],data)}
 if read_i32(info,0)<i.history_count{
  index,found:=loop_record(a,read_u32(row,16),39);if !found||read_i32(index,0)!=read_i32(row,20)||read_i32(index,20)!=read_i32(row,28){return i,false}
  if read_i32(row,20)>=0{data,found:=loop_record(a,read_u32(row,24),32);if !found{return i,false};copy(i.first[:],data);i.first_present=true}
  if read_i32(row,28)>=0{data,found:=loop_record(a,read_u32(row,32),32);if !found{return i,false};copy(i.sixth[:],data);i.sixth_present=true}
 }
 player:=-1
 for j in 0..<40{p:=PLAYERS+j*STRIDE;if read_u32(a,p+0x69)==staff_token{if player>=0{return i,false};player=j;i.live_present=true;copy(i.live[:],a[p:p+STRIDE])}}
 if player<0{return i,false}
 //006E0230 passes NULL for the live-player argument of its rating matrix.
 if c.policy==0x8C1{i.live_present=false}
 current,date_ok:=loop_record(a,read_u32(a,0xFF01C),8);scratch,scratch_ok:=loop_record(a,read_u32(a,0xFF020),8)
 if !date_ok||!scratch_ok{return i,false}
 //0062C590/0062ED70 return before touching a row for generated staff.
 // An absent in-range row remains unknown; out-of-range needs no row.
 if read_i32(staff,0)<i.staff_limit {
  recovery,rec_ok:=loop_record(a,read_u32(a,0xFF040+player*4),31);if !rec_ok{return i,false}
  copy(i.recovery.row[:],recovery)
 }
 copy(i.recovery.current[:],current);copy(i.recovery.date_scratch[:],scratch)
 i.recovery.club24=read_u32(staff,0x24)!=0;i.recovery.club39=read_u32(staff,0x39)!=0;i.recovery.info34=i8(info[0x34]);i.recovery.index_limit=read_i32(a,0xFF02C)-1
 count:=int(read_u32(a,0xFF02C));if count<0||count>100000{return i,false}
 if count>0{i.injuries,ok=loop_record(a,read_u32(a,0xFF028),count*48);if !ok{return i,false}}
 return i,true
}
