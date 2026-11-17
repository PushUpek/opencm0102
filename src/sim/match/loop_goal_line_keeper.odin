package match
import n "../numeric"
import r "../random"
import g "../geometry"

//0070A910, normal attacking-end caller from006FFE87. The low outcome
// classes return without moving the ball; the parent then schedules it.
loop_goal_line_keeper :: proc(s:^Match_State,table:[]i32,p:int,own_end:bool=false,distance_bits:u32=0)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27]
 first,ok:=r.bounded(&s.model.random,table,2000,pc);if !ok{return {subject=p}}
 second,good:=r.bounded(&s.model.random,table,1000,pc);if !good{return {subject=p}}
 delta:=(second-first)*(i32(i8(a[0x8EAA]))+1)
 distance:=distance_bits;if distance==0{distance=s.loop_accept_values[1]}
 score,valid:=n.goal_line_keeper_threshold(delta,distance,pc);if !valid{return {subject=p}}
 keeper,found:=loop_keeper(a,own_end?int(side):int(side==0));if !found{return {subject=p}}
 high:=i8(a[0x8EA9])>=4
 rating:=i16(0)
 if (!own_end||keeper!=p)&&a[keeper+0x2B]<=1&&read_u32(a,keeper+0x19E)!=0&&role_query(a,0,keeper)==1{
  gate:=pass_target_gate({side=i8(a[keeper+0x27]),x=i8(a[keeper+0x102]),y=i8(a[keeper+0x103]),target_y=i8(a[p+0x103]),busy=a[keeper+0x2B],role_ok=true})
  if !gate.proceed{return {ok=true,subject=p,boundary=0x00700420}}
  covers,known:=loop_keeper_covers(s,keeper,i8(a[p+0x102]),i8(a[p+0x103]));if !known{return {subject=p}}
  if !covers{return {ok=true,subject=p,boundary=0x00700583}}
  response:Loop_Off_Ball
  rating,response=loop_keeper_response_rating(s,table,p,keeper,high)
  if !response.ok||response.boundary!=0{return response}
 }
 _=rating // Used by the currently unported on-target outcome branch.
 outcome,bound,outcome_ok:=g.goal_line_keeper_outcome(score,high);if !outcome_ok{return {subject=p}}
 if bound!=0{
  draw,draw_ok:=r.bounded(&s.model.random,table,bound,pc);if !draw_ok{return {subject=p}}
  outcome,_,outcome_ok=g.goal_line_keeper_outcome(score,high,draw);if !outcome_ok{return {subject=p}}
 }
 //006BBA50: return -1 unless a saved commentary source is present.
 ordinary:=a[0x475A]==0||read_u32(a,0x4761)==0
 if !own_end&&ordinary{a[p+0x0A]+=1;if outcome==1{a[p+0x0B]+=1}}
 //0070C2C5: the own-end miss classes2..11 have no arena effects.
 //Score-context writes dead locals here. Deflection and on-target tails
 //remain explicit boundaries before their first effects.
 if own_end{
  if outcome==1{
   if read_u32(a,0xFF324)<131{return {ok=true,subject=p,boundary=0x0070C3C9}}
   return loop_own_end_parry(s,table,p,keeper,score,rating)
  }
  if outcome>=12{return {ok=true,subject=p,boundary=0x0070C26F}}
  return {ok=true,subject=p}
 }
 //006CE310 writes caller locals only. None is read by the miss cases.
 if outcome==1{return {ok=true,subject=p,boundary=0x0070AD1E}}
 if outcome>=8&&outcome<=13{
  notice:=loop_commentary_apply(s,table,p,{0x1FC6+u32(outcome)-8,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
  if !notice.ok||notice.boundary!=0{return notice}
 }
 if outcome>=12{return {ok=true,subject=p,boundary=0x0070AC1A}}
 return {ok=true,subject=p}
}
