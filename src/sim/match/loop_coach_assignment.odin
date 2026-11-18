package match
import g "../geometry"

Coach_Assignment_Context :: struct {state:^Match_State}
@(private)
loop_coach_rating_observer :: proc(ctx:rawptr,candidate,column:int)->bool{
 s:=(cast(^Coach_Assignment_Context)ctx).state;a:=s.fixture.arena[:];c:=&s.loop_coach
 input,valid:=loop_coach_rating_input(s,candidate,column);if !valid{return false}
 result,ok:=g.coach_domestic_score(input);if !ok||result.value!=c.ratings[candidate][column]{return false}
 player:=-1;for j in 0..<40{if read_u32(a,PLAYERS+j*STRIDE+0x69)==c.candidates[candidate]{player=j;break}}
 if player<0{return false}
 if read_i32(input.staff[:],0)<input.staff_limit {
  row,row_ok:=loop_record(a,read_u32(a,0xFF040+player*4),31);if !row_ok{return false};copy(row,result.recovery.row[:])
 }
 if result.date_scratch_written{scratch,scratch_ok:=loop_record(a,read_u32(a,0xFF020),8);if !scratch_ok{return false};copy(scratch,result.recovery.date_scratch[:])}
 if result.link_cache_written{
  table_count:=int(read_u32(a,0xFF810));rows,table_ok:=loop_record(a,read_u32(a,0xFF80C),table_count*36);if !table_ok{return false}
  token:=u32(0);found:=false
  for j in 0..<table_count{if read_u32(rows,j*36)==read_u32(input.staff[:],0){found=true;if result.link_cache_index>=0{if read_i32(rows,j*36+8)!=result.link_cache_index{return false};token=read_u32(rows,j*36+12)};break}}
  if !found{return false};put_u32(a,0xFF818,1);put_u32(a,0xFF81C,token);put_u32(a,0xFF820,transmute(u32)result.link_cache_index)
 }
 c.rating_calls+=1
 return true
}

// 006E2000 on actually computed006E2F20 scores. The current warm-record
// closure guarantees rating values are stable; the observer repeats effects
// in the original call order instead of copying an original score matrix.
loop_coach_compute_assignment :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball{
 c:=&s.loop_coach
 plan:=g.Coach_Assignment_Input{count=c.count,positions=c.positions}
 for candidate in 0..<c.count{for column in 0..<c.positions{
  input,valid:=loop_coach_rating_input(s,candidate,column);if !valid{return {ok=true,boundary=0x006E2F20}}
  if read_i32(input.staff[:],0)<input.staff_limit&&read_u32(input.recovery.row[:],0)!=read_u32(input.recovery.current[:],0){return {ok=true,boundary=0x0062C680}}
  result,ok:=g.coach_domestic_score(input);if !ok{return {ok=true,boundary=0x006E2F20}}
  if result.recovery.row!=input.recovery.row{return {ok=true,boundary=0x0062C680}}
  c.ratings[candidate][column]=result.value;plan.ratings[candidate][column]=result.value;plan.valid[candidate]=true
 }}
 ctx:=Coach_Assignment_Context{state=s};plan.rating_context=&ctx;plan.rating_observer=loop_coach_rating_observer
 selected,ok:=g.coach_assignment(plan);if !ok||selected.returned!=1{return {}}
 for column in 0..<c.positions{index:=selected.selected[column];if index<0||index>=c.count{return {}};c.selected[column]=c.candidates[index]}
 return {ok=true}
}

loop_coach_assignment :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball{
 step:=loop_coach_compute_assignment(s,table);if !step.ok||step.boundary!=0{return step}
 if s.loop_checkpoint==0x006E141A{return {ok=true,boundary=0x006E141A}}
 return loop_coach_apply_selected(s,table)
}

//006E141A..006E16E4 without substitutions.119 also permits a computed
// permutation of active slots; all candidates are checked before any write.
loop_coach_apply_selected :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball{
 if read_u32(s.fixture.arena[:],0xFF324)>=120{return loop_coach_substitute(s,table)}
 a:=s.fixture.arena[:];c:=&s.loop_coach;team,team_ok:=loop_record(a,c.team,208);if !team_ok{return {}}
 side:=int(team[0x18]);if side>1{return {}}
 roster:=PLAYERS+side*20*STRIDE
 players:[20]int;slots:[20]u8;change:[20]bool
 for candidate in 0..<c.count{
  p:=-1;for j in 0..<20{at:=roster+j*STRIDE;if read_u32(a,at+0x69)==c.candidates[candidate]{p=at;break}}
  if p<0{return {ok=true,boundary=0x006E1452}}
  column:=-1;for j in 0..<c.positions{if c.selected[j]==c.candidates[candidate]{column=j;break}}
  slot:=i8(a[p+0x19])
  if column>=0{
   if slot<0{return {ok=true,boundary=0x006E141A}}
   if u8(slot)!=c.slots[column] {
    if read_u32(a,0xFF324)<119{return {ok=true,boundary=0x006E141A}}
    players[candidate]=p;slots[candidate]=c.slots[column];change[candidate]=true
   }
  }else if slot!= -1{return {ok=true,boundary=0x006E141A}}
 }
 //006E15B6 writes only player+19 for already active selected candidates.
 for candidate in 0..<c.count{if change[candidate]{a[players[candidate]+0x19]=slots[candidate]}}
 // Original006CE0F0 clears the requested cache;006CE110 refreshes both sides.
 put_u32(a,0xF59E+side*4,0)
 input,input_ok:=loop_keeper_input(a);if !input_ok{return {}}
 input.side=i8(side);result,result_ok:=g.keeper_lookup(input);if !result_ok{return {}}
 loop_keeper_store(a,&result)
 return {ok=true}
}
