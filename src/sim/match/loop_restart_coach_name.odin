package match
import rec "../records"

loop_restart_home_coach_name :: proc(s:^Match_State)->(equal,known:bool){
 a:=s.fixture.arena[:];token:=read_u32(a,0x904D);if token==0{return false,true}
 if read_u32(a,0xFF324)<143||read_u32(a,0xFF8DC)!=0x314D4E52{return false,false}
 coach,ok:=loop_record(a,token,16);if !ok{return false,false}
 input:=rec.Staff_Full_Name_Input{staff_present=true,session_present=read_u32(a,0xFF8E0)!=0,current_human_present=read_u32(a,0xFF8E4)!=0,alias_table=read_u32(a,0xFF8E8)}
 names:[3][]u8
 fields:=[3]int{4,8,12};for field,j in fields{
  if pointer:=read_u32(coach,field);pointer!=0{
   raw,valid:=loop_record(a,pointer,256);if !valid{return false,false};end:=-1;for b,k in raw{if b==0{end=k;break}};if end<0{return false,false};names[j]=raw[:end+1]
  }
 }
 input.first=names[0];input.last=names[1];input.common=names[2]
 size:=int(read_u32(a,0xFF8F0));if size<1||size>256{return false,false}
 input.literal,ok=loop_record(a,read_u32(a,0xFF8EC),size);if !ok{return false,false}
 value,valid:=rec.staff_full_name_equal(input);return value.equal,valid
}
