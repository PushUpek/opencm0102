package match
import g "../geometry"

//006E141A..006E16A9: use only the independently computed assignment.
loop_coach_substitute :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball{
 a:=s.fixture.arena[:];c:=&s.loop_coach
 team,valid:=loop_record(a,c.team,208);if !valid{return {}}
 side:=int(team[0x18]);if side>1{return {}}
 roster:=PLAYERS+side*20*STRIDE
 players,columns:[20]int
 for candidate in 0..<c.count{
  p:=-1;for j in 0..<20{at:=roster+j*STRIDE;if read_u32(a,at+0x69)==c.candidates[candidate]{p=at;break}}
  if p<0{return {ok=true,boundary=0x006E1452}}
  column:=-1;for j in 0..<c.positions{if c.selected[j]==c.candidates[candidate]{column=j;break}}
  slot:=i8(a[p+0x19]);if column>=0&&slot<0&&slot!= -1{return {ok=true,boundary=0x006E15A7}}
  players[candidate]=p;columns[candidate]=column
 }
 incoming,outgoing:[20]int;in_count,out_count:=0,0
 for candidate in 0..<c.count{
  p,column:=players[candidate],columns[candidate];slot:=i8(a[p+0x19])
  if column>=0{
   if slot== -1{
    team[0x17]-=1
    if !loop_coach_grid_add(a,p){return {ok=true,boundary=0x006CDD00}}
    a[p+0x1F]=loop_coach_sub_minute(a)
    incoming[in_count]=p;in_count+=1
   }
   a[p+0x19]=c.slots[column]
  }else if slot!= -1{
   if !loop_coach_grid_remove(a,p){return {ok=true,boundary=0x006CDD50}}
   a[p+0x19]=252;a[p+0x1E]=1;a[p+0x20]=loop_coach_sub_minute(a)
   outgoing[out_count]=p;out_count+=1
  }
 }
 put_u32(a,0xF59E+side*4,0)
 input,input_ok:=loop_keeper_input(a);if !input_ok{return {}}
 input.side=i8(side);result,result_ok:=g.keeper_lookup(input);if !result_ok{return {}}
 loop_keeper_store(a,&result)
 if in_count==0{return {ok=true}}
 if in_count!=out_count{return {ok=true,boundary=0x006E171B}}
 return loop_coach_sub_notice(s,table,incoming[:in_count],outgoing[:out_count],side)
}

loop_coach_sub_minute :: proc(a:[]u8)->u8{
 // Signed clock/11, then a signed-byte cap for the actual period.
 minute:=i8(i16(read_u16(a,0x8ED0))/11)
 switch i16(read_u16(a,0x8ED4)){
 case 495:minute=min(minute,i8(45))
 case 990:minute=min(minute,i8(90))
 case 1155:minute=min(minute,i8(105))
 case 1320:minute=min(minute,i8(120))
 }
 return u8(minute)
}

//006CDD00 appends at8,6 even if stale bench coordinates equal8,6.
loop_coach_grid_add :: proc(a:[]u8,p:int)->bool{
 side:=int(i8(a[p+0x27]));if side<0||side>1{return false}
 cell,valid:=grid_cell(a,0,8,6);if !valid{return false}
 count:=int(i8(a[cell+0x58+side]));if count<0||count>=11{return false}
 a[p+0x102]=8;a[p+0x103]=6
 put_u32(a,cell+side*44+count*4,FIXTURE_BASE+u32(p))
 a[p+0x28]=u8(count);a[cell+0x58+side]=u8(count+1)
 return true
}

//006CDD50 with flagFF only. Both bucket and marking lists remove by
// swapping the last element; their unused pointer cells remain untouched.
loop_coach_grid_remove :: proc(a:[]u8,p:int)->bool{
 if i8(a[p+0x19])<0{return true}
 side:=int(i8(a[p+0x27]));if side<0||side>1{return false}
 cell,valid:=grid_cell(a,0,i8(a[p+0x102]),i8(a[p+0x103]));if !valid{return false}
 count:=int(i8(a[cell+0x58+side]));index:=int(i8(a[p+0x28]))
 if count<=0||count>11||index<0||index>=count{return false}
 base:=cell+side*44;last:=read_u32(a,base+(count-1)*4)
 moved,ok:=loop_record(a,last,STRIDE);if !ok{return false}
 put_u32(a,base+index*4,last);a[cell+0x58+side]=u8(count-1);moved[0x28]=u8(index)
 if target:=read_u32(a,p+0x1AA);target!=0{
  marked,ok:=loop_record(a,target,STRIDE);if !ok{return false}
  n:=int(i8(marked[0x101]));if n>4{return false}
  for j in 0..<max(n,0){if read_u32(marked,0x1AE+j*4)==FIXTURE_BASE+u32(p){put_u32(marked,0x1AE+j*4,read_u32(marked,0x1AE+(n-1)*4));marked[0x101]=u8(n-1);break}}
  put_u32(a,p+0x1AA,0)
 }
 n:=int(i8(a[p+0x101]));if n>4{return false}
 for j in 0..<max(n,0){linked,ok:=loop_record(a,read_u32(a,p+0x1AE+j*4),STRIDE);if !ok{return false};if read_u32(linked,0x1AA)==FIXTURE_BASE+u32(p){put_u32(linked,0x1AA,0)}}
 a[p+0x101]=0
 return true
}
