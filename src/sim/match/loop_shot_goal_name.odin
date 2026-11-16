package match

//00707529's byte-wise, case-sensitive strcmp against the captured literal.
//117 supplies raw strings and typed staff pointers, never a comparison answer.
loop_shot_goal_name :: proc(s:^Match_State,p:int)->(equal,known:bool) {
 a:=s.fixture.arena[:]
 if read_u32(a,0xFF324)<117||read_u32(a,0xFF868)!=0x314D414E{return false,false}
 size:=int(read_u32(a,0xFF870));if size<1||size>256{return false,false}
 literal,ok:=loop_record(a,read_u32(a,0xFF86C),size);if !ok||literal[size-1]!=0{return false,false}
 staff,found:=loop_record(a,read_u32(a,p+0x69),12);if !found{return false,false}
 name,valid:=loop_record(a,read_u32(staff,8),size);if !valid{return false,false}
 for byte,index in literal {
  if name[index]!=byte{return false,true}
  if byte==0{return true,true}
 }
 return false,false
}
