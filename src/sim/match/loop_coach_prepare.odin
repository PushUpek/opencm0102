package match
import g "../geometry"
import r "../random"
import rec "../records"

Loop_Coach_Selection :: struct {
 team:u32,
 count,positions:int,
 candidates:[20]u32,
 roles,other_roles:[20]u16,
 slots,slot_options:[20]u8,
 options:[20]u64,
 policy:u32,
 team_options:u32,
 ratings:[20][20]i32,
 selected:[20]u32,
 rating_calls:int,
}

// 006E1090..006E1415. Build the real candidate and position inputs, without
// supplying an assignment or mutating slots before the unported006E2000.
loop_coach_prepare :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];team:=0x9032+side*0xD0
 if read_u32(a,0xFF324)<114||s.loop_checkpoint==0x006E1090{return {ok=true,boundary=0x006E1090}}
 s.loop_coach={team=FIXTURE_BASE+u32(team)}
 if a[team+0x17]==0{return {ok=true}}
 roster,tactics:=read_u32(a,team+0x23),read_u32(a,team+0x2B)
 if roster!=FIXTURE_BASE+PLAYERS+u32(side*20*STRIDE)||tactics!=FIXTURE_BASE+0x91E2+u32(side*0x18E3){return {}}
 list:[20]int;count:=0;entries:[20]g.Coach_Candidate
 for j in 0..<20{
  p:=PLAYERS+(side*20+j)*STRIDE
  if i8(a[p+0x19])<0&&!(i8(a[p+0x19])== -2&&a[p+0x1E]==0){continue}
  list[count]=j;count+=1
  entries[j]={present=true,aux_present=read_u32(a,p+0x6D)!=0,slot=i8(a[p+0x19]),role=role_query(a,0,p),performance=i16(read_u16(a,p+0x35)),energy_bits=read_u32(a,p+0x4D)}
  if entries[j].aux_present{aux,valid:=loop_record(a,read_u32(a,p+0x6D),0x10);if !valid{return {}};entries[j].goalkeeper=i8(aux[0xF])}
 }
 if count<11{return {ok=true,boundary=0x006E1105}}
 if !g.coach_candidate_sort(entries[:],list[:count],s.model.precision){return {}}
 positions:=min(count,int(i8(a[team+0x17])));if positions<0||positions>20{return {}}
 c:=&s.loop_coach;c.positions=positions
 for j in 0..<positions {
  p:=PLAYERS+(side*20+list[j])*STRIDE;slot:=i8(a[p+0x19]);injured:=slot== -2&&read_u32(a,0xFF324)>=136;if injured{slot=i8(a[p+0x1A])};if slot<0||slot>10{return {ok=true,boundary=0x006E114A}}
  c.roles[j]=role_query(a,0,p);c.slots[j]=u8(slot)
  if injured{roles,roles_ok:=loop_record(a,read_u32(a,0x8EBC+side*4),22);if !roles_ok{return {}};c.roles[j]=read_u16(roles,int(slot)*2)}
  other_table,valid:=loop_record(a,read_u32(a,0x8EC4+side*4),22);if !valid{return {}}
  c.other_roles[j]=injured?u16(0):read_u16(other_table,int(slot)*2)
  base:=int(tactics-FIXTURE_BASE)
  c.options[j]=u64(read_u32(a,base+0x188B+int(slot)*8))|u64(read_u32(a,base+0x188F+int(slot)*8))<<32
  c.slot_options[j]=a[base+0x5B4+int(slot)]
  c.candidates[j]=read_u32(a,p+0x69)
 }
 count=positions
 fixture,valid:=loop_record(a,read_u32(a,team+0x37),0x50);if !valid{return {}}
 limit:=11+int(fixture[0x4D]&15);if limit>20{return {}}
 for j in 11..<limit{p:=PLAYERS+(side*20+j)*STRIDE;if i8(a[p+0x19])== -1{if count>=20{return {}};c.candidates[count]=read_u32(a,p+0x69);count+=1}}
 c.count=count
 own,ok:=loop_record(a,read_u32(a,team+0x2F),0xD3);other,good:=loop_record(a,read_u32(a,team+0x33),0x82);if !ok||!good{return {}}
 if read_u32(a,0xFF260)!=0x31444C57{return {ok=true,boundary=0x0053B900}}
 generated,total:=read_u32(a,0xFF264),read_u32(a,0xFF268)
 national:=transmute(i32)read_u32(own,0)>=transmute(i32)(total-2*generated)
 c.policy=0x8A0CB;if national{c.policy=0x208A09D}
 if a[team+0x19]!=0{c.policy=(c.policy|0x20100)~0x80000}else{
  chosen:=false;difference:=i32(i16(read_u16(own,0x80)))-i32(i16(read_u16(other,0x80)))
  if fixture[0x3A]==1||fixture[0x3A]==9 {
   first,valid0:=r.bounded(&s.model.random,table,2000,s.model.precision);if !valid0{return {}}
   second,valid1:=r.bounded(&s.model.random,table,-4000,s.model.precision);if !valid1{return {}}
   if first+second<difference{c.policy|=0x100;chosen=true}
  }
  if !chosen {
   third,valid2:=r.bounded(&s.model.random,table,3000,s.model.precision);if !valid2{return {}}
   if third+3000<difference{c.policy|=0x100;if !national{c.policy|=0x10000}
   }else if a[team+0x1A]!=3{c.policy=(c.policy|0x100)~0x80000
   }else{
    eligible:=true
    if read_i32(fixture,0)>=0{var_ok:bool;eligible,var_ok=loop_coach_league(s,read_u32(a,team+0x2F));if !var_ok{return {ok=true,boundary=0x006E1318}}}
    if eligible{if !national{c.policy|=0x10000}}else{c.policy=(c.policy|0x100)~0x80000}
   }
  }
 }
 if a[team+0x16]!=0{c.policy|=0x800000}
 // With club+CF null the pure00600A50 result is dead at006E1377..1390.
 // Human ownership and player-preference options need the full closure.
 if manager:=read_u32(own,0xCF);manager!=0 {
  if read_u32(a,0xFF324)<147{return {ok=true,boundary=0x006E1372}}
  record,found:=loop_record(a,manager,4);if !found{return {ok=true,boundary=0x006E1372}}
  id:=read_u32(record,0);limit:=read_u32(a,0xFF174)
  // Existing direct-root model has the same (club,1,1,NULL,0) tuple.
  // Parent traversal and a nonzero options row remain outside this closure.
  admitted,known:=rec.notify_gate_direct(true,{club_id=transmute(i32)read_u32(own,0),manager_present=true,manager_id=transmute(i32)id,global_count=limit,global_2350=generated,global_235c=total})
  if !known{return {ok=true,boundary=0x006E1372}}
  if admitted&&a[team+0x19]==0 {
   flag,known:=loop_restart_notify_flag(s,id);if !known{return {ok=true,boundary=0x005FD210}}
   if flag!=0{return {ok=true,boundary=0x005FEA50}}
  }
 }
 c.team_options=read_u32(a,int(tactics-FIXTURE_BASE)+0x584)
 if read_u32(a,0xFF324)>=115&&s.loop_checkpoint!=0x006E1415{return loop_coach_assignment(s,table)}
 return {ok=true,boundary=0x006E1415}
}
